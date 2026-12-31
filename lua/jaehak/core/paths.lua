local utils = require('jaehak.core.utils')
local M = {}

local config_dir = vim.fn.stdpath('config')
local data_dir   = vim.fn.stdpath('data')
local cache_dir  = vim.fn.stdpath('cache')
local home_dir   = vim.fn.expand('$HOME')

M.nvim = {
	config             = config_dir .. "/lua/jaehak/plugins",
	data               = data_dir .. "/lazy",
	python             = home_dir .. '/.config/.Nvim_venv/Scripts/python',		-- use python support
	luarocks           = home_dir .. '/scoop/apps/luarocks/current/rocks/share/lua/5.4',
	treesitter_queries = config_dir .. "/queries/nvim-treesitter",
	wordlist_korean    = config_dir .. '/queries/dictionary/wordslist_korean.txt',
	rainbow_queries    = config_dir .. '/queries/rainbow-delimiters.nvim',
	fugit2    		   = config_dir .. '/queries/fugit2',
	mason              = data_dir .. '/mason/bin',
	debugpy_python     = data_dir .. '/mason/packages/debugpy/venv/Scripts/pythonw.exe',
	lsp                = config_dir .. '/lsp',
	undo               = data_dir .. '/undo',
	ext_editor         = config_dir .. '/lua/jaehak/core/ext_editor/child.lua',
}

local check_matlab_dir = function ()
	local path_installed = vim.fs.normalize(vim.env.XDG_CONFIG_HOME or '') .. '/installed'
	local candidate = {
		'C:/Program Files/MATLAB/R2024b/bin',
		'C:/Program Files/MATLAB/R2024a/bin',
		path_installed .. '/MATLAB/R2026b/bin',
	}

	for _, value in pairs(candidate) do
		if vim.fn.isdirectory(value) == 1 then
			return value
		end
	end

	vim.api.nvim_echo({{'User Error : matlab doesn\'t be installed'}}, true, {err = true})
	return ''
end

M.shell = {
	aliase = home_dir .. '/.config/Dotfiles/clink/usercmds/aliase.cmd',
}

M.lsp = {
	ruff = {
		config_path   = config_dir .. '/queries/ruff/ruff.toml',
		cache_path    = cache_dir .. '/.ruff_cache',
		log_path      = data_dir .. '/ruff.log',
	},
	matlab = check_matlab_dir()
}

M.project = {
	matlab = 'D:/MATLAB_Project',
}

M.session = {
	saved = data_dir .. '/sessions/session_saved.txt'
}

M.last_session = {
	saved = data_dir .. '/last-sessions/last-session_saved.txt'
}

M.obsidian = {
	personal = home_dir .. '/Obsidian_Nvim/Personal',
	project = home_dir .. '/Obsidian_Nvim/Project',
}

M.Filetypes = {
	ForTreesitter = {
		'lua',
		'c',
		'cpp',
		'make',
		'cmake',
		'lnk', -- linkerscript for .ld / .cmd file in c
		'matlab',
		'python',
		'vim',
		'markdown',
		'html',
		'json',
		'jq',
		'toml',
		'diff',
		'config',
		'powershell',
		'bash',
		'zsh',
		'sh',
		'tex',
		'latex',
		'bib',
	},
	ForIlluminate = { 'lua', 'matlab', 'json', 'python', 'text', 'markdown' },
	ForCode = { 'lua', 'matlab', 'json', 'python' },
}

M.config_dir = config_dir
M.data_dir   = data_dir
M.cache_dir  = cache_dir
M.home_dir   = home_dir

if not vim.g.has_win32 then -- vim.g.has_win32 cannot be loaded in this situation
	M = utils.SlashChange(M, '\\', '/')
end

return M
