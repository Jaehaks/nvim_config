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

return M
