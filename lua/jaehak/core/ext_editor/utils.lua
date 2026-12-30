local M = {}

--- When turning config on "Show last response in external editor", last reply of claude code is added with prepending as '# ' commented at every line
--- They look like headings in markdown, so remove '# ' to show the response as original markdown.
--- After the editor is closed, last reply will be gone in claude code prompt
--- Claude Code ignore contents enclosed "# --- Claude's last response ~ " and "# --- Write your reply below ~ ", not line by line '# ' character
--- So all '# ' inside these pattern is removed
---@param bufnr integer
function M.uncomment_last_response(bufnr)
	-- BufWinEnter can be fired again for the same buffer. don't remove '# ' twice (ex. comments in code block)
	if vim.b[bufnr].response_uncommented then return end

	local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
	if not vim.startswith(lines[1] or '', "# ─── Claude's last response") then return end

	for i = 2, #lines do
		if vim.startswith(lines[i], '# ─── Write your reply below') then -- at last line
			vim.api.nvim_buf_set_lines(bufnr, 1, i - 1, false, vim.list_slice(lines, 2, i - 1))
			vim.b[bufnr].response_uncommented = true
			vim.bo[bufnr].modified = false -- When the external editor first opens, it must be in a completed modifying state to prevent error when :q
			-- bufload() in parent.lua fires BufWinEnter in temporary window before the real window is opened.
			-- so find the window after it is opened
			vim.schedule(function()
				local winnr = vim.fn.bufwinid(bufnr)
				if winnr ~= -1 then
					vim.api.nvim_win_set_cursor(winnr, { vim.api.nvim_buf_line_count(bufnr), 0 }) -- move cursor to last line
				end
			end)
			return
		end
		lines[i] = lines[i]:gsub('^# ?', '')
		-- if the response itself has the separator text, break it. or the rest of the response remains in prompt
		lines[i] = lines[i]:gsub('# ─── Write your reply below', '#─── Write your reply below')
	end
end

--------------------------------------------------------
--- transcript setting in external editor in claude code
--------------------------------------------------------
local ns_transcript = vim.api.nvim_create_namespace('claude_transcript')

--- register highlight groups for transcript
local hl_transcript = {
	ClaudePrompt      = { fg = '#131313', bg = '#81d02a', bold = true }, -- ❯ my prompt
	ClaudeAnswer      = { fg = '#2dd4bf', bold = true },                 -- ● start of answer, name of tool
	ClaudeMeta        = { fg = '#7f8c98' },                              -- output of tool, 'Ran ..', '✻ .. done', '※ recap'
	ClaudeAdded       = { fg = '#ffffff', bg = '#005f00' },              -- + line of diff, same with claude code (ANSI 22)
	ClaudeRemoved     = { fg = '#ffffff', bg = '#5f0000' },              -- - line of diff, same with claude code (ANSI 52)
	ClaudeTableHead   = { fg = '#87bcff', bold = true },                 -- first row of table
	ClaudeTableBorder = { fg = '#4b6479' },                              -- border of table
}
for name, hl in pairs(hl_transcript) do
	vim.api.nvim_set_hl(0, name, hl)
end

--- highlight each line of transcript by its first character
---@param bufnr integer
local function highlight_transcript(bufnr)
	-- clear previous highlight
	vim.api.nvim_buf_clear_namespace(bufnr, ns_transcript, 0, -1)

	-- recap : recapitulation, A summary of work done so far during idle time
	-- output : result of tool execution including code change
	---@type 'prompt'|'output'|'recap'|'table_head'|nil block which continues to next line
	local block = nil
	local sign_col = nil ---@type integer? column of '+' / '-' in diff
	for i, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)) do
		local function mark(group, s, e) -- s, e are 0-indexed byte, whole line is default
			vim.api.nvim_buf_set_extmark(bufnr, ns_transcript, i - 1, s or 0, { end_col = e or #line, hl_group = group })
		end

		--- check which block the current line belongs to
		local is_folded = line:find('%(ctrl%+o to expand%)$') ~= nil -- 'check shell command region (ctrl+o to expand)'
			-- end
		if block == 'prompt' and (is_folded or line:find('^%S')) then block = nil end -- prompt can have blank lines
		if block == 'recap' and not line:find('^  ') then block = nil end -- until blank line
		if block == 'output' and not line:find('^     ') and line ~= '' then block = nil end -- until indent is reduced

			-- start
		if vim.startswith(line, '❯') then
			block = 'prompt'
		elseif line:find('^  ⎿') then
			block = 'output'
			sign_col = nil
		elseif vim.startswith(line, '※') then
			block = 'recap'
		end

		-- highlight depends on block
		if block == 'prompt' then
			mark('ClaudePrompt')
		elseif block == 'output' then
			local col, sign = line:match('^%s+%d+ ()([+-])')
			sign_col = col or sign_col
			-- wrapped line of diff has no line number, but the sign is at the same column
			if not sign and sign_col and line:sub(1, sign_col - 1):find('^%s+$') then
				sign = line:sub(sign_col, sign_col)
			end
			mark(sign == '+' and 'ClaudeAdded' or sign == '-' and 'ClaudeRemoved' or 'ClaudeMeta')
		elseif vim.startswith(line, '●') then
			local _, e = line:find('^● [%w_-]+%f[(]') -- tool call : ● Bash(...)
			mark('ClaudeAnswer', 0, e or #'●')
		elseif block == 'recap' or is_folded or line:find('^✻') or line:find('^∷') then
			mark('ClaudeMeta')
		elseif line:find('^  ┌') or line:find('^  ├') or line:find('^  └') then
			block = line:find('^  ┌') and 'table_head' or nil
			mark('ClaudeTableBorder')
		elseif line:find('^  │') then
			if block == 'table_head' then mark('ClaudeTableHead') end
			for s, e in line:gmatch('()│()') do mark('ClaudeTableBorder', s - 1, e - 1) end
		end
	end
end

--- move cursor to previous / next prompt in transcript, [count] is supported
---@param flags string flags of search(), 'b' is backward
local function jump_prompt(flags)
	vim.cmd("normal! m'") -- add current position to jumplist to enable <C-o> (go back)
	for _ = 1, vim.v.count1 do -- [count]{ support
		if vim.fn.search('^❯', flags .. 'W') == 0 then break end
		-- Move cursor to pattern matching line
		-- if it is valid, the result is line number, or 0
		-- 'b' : backward
		-- 'W' : Don't wrap around after top / bottom
	end
	vim.cmd('normal! zt') -- move screen focus to show cursor line is top
end

--- highlight contents and set keymaps to move between prompts in transcript of Claude Code
---@param bufnr integer
function M.setup_transcript(bufnr)
	highlight_transcript(bufnr)
	vim.keymap.set({ 'n', 'x' }, '{', function() jump_prompt('b') end, { buf = bufnr, desc = 'Previous prompt' })
	vim.keymap.set({ 'n', 'x' }, '}', function() jump_prompt('') end, { buf = bufnr, desc = 'Next prompt' })
end

return M
