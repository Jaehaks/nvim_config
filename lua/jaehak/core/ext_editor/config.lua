--- configs for each case which calls external editor
--- To add a case : declare it with inherit() and append it to 'cases'

---@class ext_editor.config
---@field pattern? string lua pattern to find in full file path (separator is always '/')
---@field bo? table<string, any> buffer options
---@field wo? table<string, any> window options
---@field win? vim.api.keyset.win_config
---@field mention? boolean if true, sending @mention feature to external editor is enabled
---@field posthook? fun(bufnr: integer, winnr: integer)

--- default config, it is used as it is when there are no matched cases
---@type ext_editor.config
local default = {
	bo = {
		buflisted = false, -- don't list in :ls
		swapfile = false,  -- don't make swapfile
	},
	wo = {
		-- winfixheight = true, -- for split mode
		winbar = 'Editor (:wq to close)',
	},
	win = {
		--- floating mode
		-- relative = 'editor',
		-- width = 1,
		-- height = 0.3,
		-- border = 'none',

		--- split mode
		split = 'below', -- split window at bottom
		win = -1, -- botright for split
		height = 0.3,
	},
}

--- inherit common config. bo/wo are merged, the others (win, ...) are replaced entirely
---@param opts ext_editor.config
---@return ext_editor.config
local function inherit(opts)
	local cfg = vim.tbl_extend('force', default, opts)
	cfg.bo = vim.tbl_extend('force', default.bo, opts.bo or {})
	cfg.wo = vim.tbl_extend('force', default.wo, opts.wo or {})
	return cfg
end

-- claude code : edit prompt (chat:externalEditor)
local prompt_claudecode = inherit({
	pattern = '/claude%-prompt%-[^/]*%.md$',
	wo = { winbar = 'Prompt (:wq to close)' },
	mention = true,
})

-- claude code : show conversation, 'v' in verbose mode (ctrl+o)
local transcript_claudecode = inherit({
	pattern = '/cc%-transcript%-[^/]*%.txt$',
	bo = { modifiable = false }, -- read only, edited contents are not used by claude code
	wo = { winbar = 'Transcript (:q to close)' },
	win = { split = 'below', win = -1, height = 0.8 },
	posthook = function(bufnr, winnr) -- start from the latest message
		vim.api.nvim_win_set_cursor(winnr, { vim.api.nvim_buf_line_count(bufnr), 0 })
	end,
})

-- the first matched case is used
local cases = {
	prompt_claudecode,
	transcript_claudecode,
}

local M = {}

--- get proper config by file name rule
---@param path string absolute file path
---@return ext_editor.config
function M.resolve(path)
	path = path:gsub('\\', '/') -- unify separator to write pattern easily
	for _, cfg in ipairs(cases) do
		if path:find(cfg.pattern) then
			return cfg
		end
	end
	return default
end

return M
