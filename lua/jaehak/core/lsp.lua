local utils = require('jaehak.core.utils')

-- #############################################################
-- ####### environment variable for lsp
-- #############################################################
local sep = vim.g.has_win32 and ';' or ':'
vim.env.PATH = require('jaehak.core.paths').nvim.mason .. sep .. vim.env.PATH -- call lsp without mason
vim.env.RUFF_CACHE_DIR = require('jaehak.core.paths').lsp.ruff.cache_path --  set ruff cache directory
local pid = {
	pyrefly = {}
}

-- #############################################################
-- ####### set diagnostics as numhl to distinguish with gitsign
-- #############################################################
-- global lsp diagnostic configuration at neovim v0.11
-- The highlights group must be defined at startup. if not, diagnostics in signcolumn cannot be shown first try.
vim.api.nvim_set_hl(0, "DiagnosticERRORReverse", { bg = "#FC5142", fg = "#000000" })
vim.api.nvim_set_hl(0, "DiagnosticWARNReverse",  { bg = "#E3D18A", fg = "#000000" })
vim.api.nvim_set_hl(0, "DiagnosticINFOReverse",  { bg = "#87BCFF", fg = "#000000" })
vim.api.nvim_set_hl(0, "DiagnosticHINTReverse",  { bg = "#7FD8CA", fg = "#000000" })
vim.diagnostic.config({
	signs = {
		priority = 5,
		text = {
			[vim.diagnostic.severity.ERROR] = ' ',
			[vim.diagnostic.severity.WARN]  = ' ',
			[vim.diagnostic.severity.INFO]  = ' ',
			[vim.diagnostic.severity.HINT]  = ' ',
		},
		numhl = {
			[vim.diagnostic.severity.ERROR] = 'DiagnosticERRORReverse',
			[vim.diagnostic.severity.WARN]  = 'DiagnosticWARNReverse',
			[vim.diagnostic.severity.INFO]  = 'DiagnosticINFOReverse',
			[vim.diagnostic.severity.HINT]  = 'DiagnosticHINTReverse',
		}
	},
	float = {
		format = function (diag)
			return string.format('%s (%s)', diag.message, diag.source)
		end,
		border = 'rounded',
	},
	underline     = false, -- disable underline representation
	severity_sort = true,  -- enable sort by severity when it collide in one line
	virtual_text  = false  -- default is false in neovim v0.11
})


-- #############################################################
-- ####### common lsp configuration
-- #############################################################

-- this function is from blink.cmp
local function get_lsp_capabilities(override, include_nvim_defaults)
	return vim.tbl_deep_extend('force', include_nvim_defaults and vim.lsp.protocol.make_client_capabilities() or {}, {
		general = {
			-- Unify position encodings for lsp
			-- positionEncodings : encoding list that clients notice it to lsp server
			-- utf-16 is default value for most lsp. utf-8/32 not used.
			-- luals, pyright, rust supports utf-8 but these are also supports utf16
			positionEncodings = {'utf-16'}
		},
		textDocument = {
			completion = {
				completionItem = {
					snippetSupport = true,
					commitCharactersSupport = false, -- todo:
					documentationFormat = { 'markdown', 'plaintext' },
					deprecatedSupport = true,
					preselectSupport = false, -- todo:
					tagSupport = { valueSet = { 1 } }, -- deprecated
					insertReplaceSupport = true, -- todo:
					resolveSupport = {
						properties = {
							'documentation',
							'detail',
							'additionalTextEdits',
							'command',
							'data',
							-- todo: support more properties? should test if it improves latency
						},
					},
					insertTextModeSupport = {
						-- todo: support adjustIndentation
						valueSet = { 1 }, -- asIs
					},
					labelDetailsSupport = true,
				},
				completionList = {
					itemDefaults = {
						'commitCharacters',
						'editRange',
						'insertTextFormat',
						'insertTextMode',
						'data',
					},
				},

				contextSupport = true,
				insertTextMode = 1, -- asIs
			},
		},
	}, override or {})
end

local capabilities = get_lsp_capabilities()

-- disable auto highlight from lsp capabilities for colorcode after nvim 0.12
capabilities.textDocument.colorProvider = nil -- disable server color highlighter
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("LspGlobalConfig", { clear = true }),
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if not client then return end
        client.server_capabilities.colorProvider = false -- disable serer color highlighter
    end,
})

-- vim.lsp.config is extension of vim.lsp.ClientConfig
-- but root_dir must be set by independent lsp server
vim.lsp.config('*', {
	root_dir = function (bufnr, cb)
		local bufname = vim.api.nvim_buf_get_name(bufnr)
		local root = vim.fs.root(bufnr, {'.git'}) or vim.fs.dirname(bufname)
		-- root directory must be transferred to callback function to recognize
		cb(root)
	end,
	capabilities = capabilities
})




-- WARN: it doesn't matter what you set the config name, but it must not contains underscore('_') in the name
-- #############################################################
-- ####### lus-ls config
-- #############################################################
local root_dir_lua = function (bufnr, cb)
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	local root = vim.fs.root(bufnr, {
		'luarc.json',
		'.luarc.json',
		'.git'
	}) or vim.fs.dirname(bufname)
	cb(root)
end
vim.lsp.config('lua_ls', {
	cmd = {'lua-language-server'},
	filetypes = {'lua'},
	root_dir = root_dir_lua,
	settings = {
		Lua = {
			completion = {
				callSnippet = 'Replace',	-- neodev.nvim completion
				showWord = 'Disable' -- disable word suggestion of lsp
			},
			diagnostics = {
				disable = {
					'missing-parameter',	-- disable diagnostics about whether all fields are filled
					'missing-fields',
					'unused-function',
				},
				globals = {'vim', 'Snacks'},	-- recognize 'vim' global to language server
				undefined_global = false,
			},
			workspace = {
				ignoreDir = {'.git'},
				checkThirdParty = false,
				library = {
					-- vim.env.VIMRUNTIME,
					-- vim.api.nvim_get_runtime_file('lua',true),

					-- `lazydev` imports vim.env.VIMRUNTIME automatically in `library` field.
					-- so you don't need to set in `library` field with `lazydev`
					-- it loads libraries which is what you declared in lua file using `require()` function when it detects.
					-- it is very convenient to write neovim lua plugins.
					-- plus, If you add source 'lazydev' in nvim-cmp, it suggests the installed plugin names in `require()`
				}
			},
		},
		single_file_support = false,
	},
})

-- #############################################################
-- ####### matlab-ls config
-- #############################################################

-- enable multiple workspace folder
-- workspaceFolder will be executed by background even though the capability is not shown in server_capabilities
local matlab_capabilities = get_lsp_capabilities()
matlab_capabilities.workspace = matlab_capabilities.workspace or {}
matlab_capabilities.workspace.workspaceFolders = true

local root_dir_matlab = require('jaehak.core.paths').home_dir
vim.lsp.config('matlab-ls', {
	cmd = {'matlab-language-server', '--stdio'},
	filetypes = {'matlab'},
	root_dir = root_dir_matlab,
	reuse_client = function (client, config) -- reuse lsp for matlab-ls
		return client.name == config.name
	end,
	settings = {
		matlab = {
			indexWorkspace = true,
			installPath = require('jaehak.core.paths').lsp.matlab,
			matlabConnectionTiming = 'onStart',
			telemetry = false, -- don't report about any problem
		},
	},
	cmd_env = {
		-- --unhandled-rejections=warn : prevent to shutdown of matlab-ls process when crashing. leave only warning log.
		-- --max-old-space-size : increase default lsp heap memory size to 4GB(default 2GB). Prevent out of memory crash
		NODE_OPTIONS = "--unhandled-rejections=warn",
	},
	single_file_support = false, -- if enabled, lsp(matlab.exe) attaches per file, too heavy
	capabilities = matlab_capabilities
})

local get_root_matlab = function (bufnr)
	local root = vim.fs.root(bufnr, { '.git' })
	if not root then
		local filepath = vim.api.nvim_buf_get_name(bufnr)
		if filepath ~= '' then
			root = vim.fn.fnamemodify(filepath, ':p:h') -- get parent directory
		else
			root = root_dir_matlab -- fallback, but rared
		end
	end
	return vim.fs.normalize(root)
end

vim.api.nvim_create_autocmd("BufEnter", {
	pattern = "*.m",
	callback = function(args)
		-- library file doesn't be attached lsp
		if string.find(args.file, 'toolbox[\\/]matlab') then
			return
		end

		-- check matlab-ls is attached and get workspaces
		local clients = vim.lsp.get_clients({ name = "matlab-ls" })
		if #clients == 0 then return end
		local client = clients[1]
		local cur_workspace_folders = client.workspace_folders or {}

		-- get workspace based on current file
		local new_workspace = get_root_matlab(args.buf)
		local new_workspace_uri = vim.uri.from_fname(new_workspace) -- make path to uri form

		-- check workspace is changed
		if not (cur_workspace_folders[1] and cur_workspace_folders[1].uri == new_workspace_uri) then
			-- replace workspace with new one
			local new_workspace_folders = {
				name = new_workspace,
				uri = new_workspace_uri,
			}
			client:notify("workspace/didChangeWorkspaceFolders", {
				event = {
					added = { new_workspace_folders },
					removed = cur_workspace_folders
				}
			})
			client.workspace_folders = { new_workspace_folders }

			-- remove attached buffers which is not in current workspace
			for bufnr, _ in pairs(client.attached_buffers) do
				local bufpath = vim.fs.normalize(vim.api.nvim_buf_get_name(bufnr))
				if bufpath ~= "" and not vim.startswith(bufpath, new_workspace) then
					vim.lsp.buf_detach_client(bufnr, client.id)
				end
			end
		end

		-- attach buffer to lsp client (lsp cannot attach buffer automatically)
		if not client.attached_buffers[args.buf] then
			vim.lsp.buf_attach_client(args.buf, client.id)
		end
	end,
})


-- grammar-guard.nvim : deprecated
-- prosesitter : deprecated
-- ltex : too heavy to load. its speed is too slow
-- #############################################################
-- ####### harper_ls language server configuration (more faster than ltex)
-- #############################################################
vim.lsp.config('harper-ls', {
	cmd = {'harper-ls', '--stdio'},
	filetypes = {'gitcommit', 'markdown', 'text', 'NeogitStatus', 'lua'},
	settings = {
		['harper-ls'] = {
			linters = {
				spell_check                  = true,
				spelled_numbers              = false,
				an_a                         = true,
				sentence_capitalization      = false,
				unclosed_quotes              = true,
				wrong_quotes                 = true,
				long_sentences               = false,
				repeated_words               = false,
				spaces                       = true,
				matcher                      = true,
				correct_number_suffix        = false,
				number_suffix_capitalization = false,
				multiple_sequential_pronouns = true,
				linking_verbs                = true,
				avoid_curses                 = false,
				terminating_conjuctions      = true,
			},
			diagnosticSeverity = 'hint', -- show the spell check as hint
			codeActions = {
				forceStable = true
			}
		}
	},
	single_file_support = false,
})



-- ###### 6) python language server configuration ###########
-- a) ruff : use code_action(but cannot all fix) / use Formatting / fast type check inherited
-- b) pyright : no code_action / no Formatting / fast type check inherited
-- c) pylsp : no code action / use Formatting / slow type check disinherited
-- flake8 is also fast, but I found that pyright / ruff are faster a more little bit
-- 		but not big differences, I understand that type checking of pyright is more accurate than ruff/flake8
-- 		pyright has more accuracy about unused variable, linter's error is shadowed by other error when it detects multiple error
-- 		organizeImports is applied to both pyright and ruff / buf ruff has code action to this
-- 		linter is not type checker... it helps code convention as formatting rule, and better style of code
--      it detects some trivial error like undefined , but it cannot detect type checking error
--      On the other hand, pyright does not support linting(better style checker)
--      but for trivial error, ruff / flake8 / pyright detect in the same time
-- (241117) : ruff_lsp is deprecated
-- cmp_nvim_lsp default_configuration add completionProvider. ruff_lsp don't use completion
-- #############################################################
-- ####### ruff : linter
-- #############################################################
-- main purpose is fast linting diagnostics
local root_dir_python = function (bufnr, cb)
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	if string.match(bufname, 'site%-packages') or
		string.match(bufname, '[\\/][Ll]ib[\\/]') then
		return
	end
	local root = vim.fs.root(bufnr, {
		'pyproject.toml',
		'pyrightconfig.json',
		'ruff.toml',
		'.ruff.toml',
		'pyrefly.toml',
		'ty.toml',
		'.git'
	}) or vim.fs.dirname(bufname)
	cb(root)
end
vim.lsp.config('ruff', {
	cmd = {'ruff', 'server'},
	filetypes = {'python'},
	root_dir = root_dir_python,
	on_init = function (client, _)
		-- lsp use ruff to formatter
		client.server_capabilities.documentFormattingProvider = false      -- enable vim.lsp.buf.format()
		client.server_capabilities.documentRangeFormattingProvider = false -- formatting will be used by confirm.nvim
		client.server_capabilities.hoverProvider = false                   -- use basedpyrigt
	end,
	init_options = {
		settings = {
			configuration = require('jaehak.core.paths').lsp.ruff.config_path,
			logFile = require('jaehak.core.paths').lsp.ruff.log_path,
			logLevel = 'warn',
			organizeImports = true, -- use code action for organizeImports
			showSyntaxErrors = true, -- show syntax error diagnostics
			codeAction = {
				disableRuleComment = { enable = false }, -- show code action about rule disabling
				fixViolation = { enable = false }, -- show code action for autofix violation
			},
			format = {			-- use conform.nvim
				preview = false,
			},
			lint = {            -- it links with ruff, but lint.args are different with ruff configuration
				enable = true,
			},
		},
	},
	single_file_support = false,
})


-- #############################################################
-- ####### basedpyright
-- #############################################################
-- main purpose is exact type checking diagnostics
-- It has very slow lsp completion to use
vim.lsp.config('basedpyright', {
	cmd = {'basedpyright-langserver', '--stdio'},
	filetypes = {'python'},
	root_dir = root_dir_python,
	on_init = function (client, _)
		-- these will be executed whenever cursor moving / typing.
		client.server_capabilities.completionProvider        = false -- use pyrefly for fast response
		client.server_capabilities.documentHighlightProvider = false -- use pyrefly for fast response
		client.server_capabilities.documentSymbolProvider    = false -- use pyrefly for fast response
		client.server_capabilities.semanticTokensProvider    = false -- use pyrefly it is more rich

		-- formatting to ruff
		client.server_capabilities.documentFormattingProvider = false -- use ruff
		client.server_capabilities.documentRangeFormattingProvider = false -- use ruff

		client.server_capabilities.definitionProvider        = false -- use pyrefly for fast response
		client.server_capabilities.declarationProvider        = false -- use pyrefly for fast response
		client.server_capabilities.typeDefinitionProvider    = false -- use pyrefly
		client.server_capabilities.renameProvider            = false -- use pyrefly as I think it is stable
	end,
	settings = { -- see https://docs.basedpyright.com/latest/configuration/language-server-settings/
		basedpyright = {
			disableOrganizeImports = true, -- use ruff instead of it
			analysis = {
				autoImportCompletions = true,
				autoSearchPaths = true, -- auto serach command paths like 'src'
				diagnosticMode = 'openFilesOnly',
				useLibraryCodeForTypes = true,
				diagnosticSeverityOverrides = {
					reportUnknownMemberType = 'none', -- ignore warning : cannot infer member type of object like matplot
					reportUnusedCallResult = 'none', -- ignore warning : If we don't use result of function, it must add '_ = '  in front of statement
				},
				exclude = {
					'**/.venv',
					'**/venv',
					'**/__pycache__',
					'**/dist',
					'**/build'
				}
			}
		},
	},
})

-- #############################################################
-- ####### pyrefly
-- #############################################################
-- main purpose is fast completion/semanticTokens
-- the alternative of it is ty, but it is experimental yet
vim.lsp.config('pyrefly', {
	cmd = {'pyrefly', 'lsp'},
	filetypes = {'python'},
	root_dir = root_dir_python,
	on_init = function (client, _)
		client.server_capabilities.codeActionProvider      = false -- basedpyright has more kinds
		client.server_capabilities.hoverProvider           = false -- basedpyright has more kinds
		client.server_capabilities.inlayHintProvider       = false -- basedpyright has more kinds
		client.server_capabilities.referencesProvider      = false -- basedpyright has more kinds
		client.server_capabilities.signatureHelpProvider   = false -- basedpyright has more kinds
		client.server_capabilities.workspaceSymbolProvider = false -- basedpyright has more kinds
		client.server_capabilities.implementationProvider = false -- basedpyright has more kinds
		client.server_capabilities.callHierarchyProvider  = false -- basedpyright has more kinds

		if vim.g.has_win32 then
			table.insert(pid.pyrefly, utils.GetProcessId('pyrefly.exe'))
		end
	end,
	on_exit = function ()
		if vim.g.has_win32 then
			for _, id in ipairs(pid.pyrefly) do
				vim.schedule(function ()
					utils.Taskkill(id)
				end)
			end
		end
	end,
	settings = {
	},
})

vim.api.nvim_create_augroup("PyreflyKill", { clear = true })
vim.api.nvim_create_autocmd('VimLeavePre', {
	group = 'PyreflyKill',
	callback = function()
		if vim.g.has_win32 then
			for _, id in ipairs(pid.pyrefly) do
				vim.schedule(function ()
					utils.Taskkill(id)
				end)
			end
		end
	end
})

-- #############################################################
-- ####### ty
-- #############################################################
-- pyrefly has error that "ENOENT: no such file or directory" after somedays
vim.lsp.config('ty', {
	cmd = {'ty', 'server'},
	filetypes = {'python'},
	root_dir = root_dir_python,
	on_init = function (client, _)
		client.server_capabilities.codeActionProvider      = false -- basedpyright has more kinds
		client.server_capabilities.hoverProvider           = false -- basedpyright has more kinds
		client.server_capabilities.inlayHintProvider       = false -- basedpyright has more kinds
		client.server_capabilities.referencesProvider      = false -- basedpyright has more kinds
		client.server_capabilities.signatureHelpProvider   = false -- basedpyright has more kinds
		client.server_capabilities.workspaceSymbolProvider = false -- basedpyright has more kinds
		client.server_capabilities.implementationProvider = false -- basedpyright has more kinds
		client.server_capabilities.callHierarchyProvider  = false -- basedpyright has more kinds
	end,
	settings = {
		ty = {
			configuration = {
				rules = {
					['unresolved-reference'] = 'warn'
				},
			}
		}
	},
})



-- #############################################################
-- ####### texlab
-- #############################################################
-- it supports lsp functions for latex
-- 1) install miktex from https://miktex.org/download not scoop
-- 2) set <miktex_install_path>/miktex/bin/x64 to PATH to make latexmk executable
-- 3) j
--
-- comments:
-- texlab supports build / forward search / reverse search and the building process is notified with fidget.nvim
-- but some operation is weak
-- %l cannot be recognized (bug), it prevent forward search
-- %f, %l must be independent item in table. I want to write -outdir depends on filename, it cannot use
-- OnSave feature is good, but I want to turn on/off like vimtex
-- sioyek main branch cannot recognize toggle_synctex at startup
local root_dir_texlab = function (bufnr, cb)
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	local root = vim.fs.root(bufnr, {
		'.latexmkrc',
		'latexmkrc',
		'.texlabroot',
		'texlabroot',
		'Tectonic.toml',
	}) or vim.fs.dirname(bufname)
	cb(root)
end

local function filter_diagnostics(diagnostics, unwanted_source)
    local filtered = {}
    for _, diag in ipairs(diagnostics) do
        if diag.source ~= unwanted_source then
            table.insert(filtered, diag)
        end
    end
    return filtered
end
local function publishDiagnostics_texlab(err, result, ctx)
	local unwanted_source = 'latex'
	result.diagnostics = filter_diagnostics(result.diagnostics, unwanted_source)
	return vim.lsp.handlers['textDocument/publishDiagnostics'](err, result, ctx)
end

vim.lsp.config('texlab', {
	cmd = {'texlab'},
	root_dir = root_dir_texlab,
	filetypes = {'tex', 'plaintex', 'bib'},
	settings = { -- see https://github.com/latex-lsp/texlab/wiki/Configuration
		texlab = {
			build = {
				onSave = false,                 -- build on save (it works when :w but not autocmd save)
				forwardSearchAfter = false,     -- perform forward search after build
			},
			chktex = { -- show warning about style linting result
				onOpenAndSave = false,
				onEdit = false,
			}
		},
	},
	handlers = {
		-- disable 'latex' source diagnostics
		['textDocument/publishDiagnostics'] = publishDiagnostics_texlab,

		-- texlab supports build / viewer
		-- but viewer doesn't executes inverse search properly
		-- build can only compile current file using %f, not main file.
		-- If you want to compile main file, remove argument %f and use config file like .latexmk or Tectonic.toml
		-- so It needs to use texflow.nvim to more flexible operation.

		-- texlab supports two diagnostics source (texlab / latex)
		-- `texlab` source shows results independent of the compile engine.
		-- `latex` source read log file and show the result of parsing.
		-- It has  not enough feature. because It doesn't find proper line of package warning.
		-- and It cannot show properly when there are multiple files.
		-- and It doesn't reset even though there are no warning in log file.
		-- I cannot understand when the `latex` source parsing and updating.
		-- It is the second reason why I use texflow.nvim
	},
})


-- #############################################################
-- ####### json-lsp config
-- #############################################################
vim.lsp.config('json_lsp', {
	cmd = {'vscode-json-language-server', '--stdio'},
	filetypes = {'json', 'jsonc'},
	init_options = {
		provideFormatter = true,
	},
})


-- #############################################################
-- ####### marksman config
-- #############################################################
-- markdown-oxide : it works weird. some strings are removed when completion for link is inserted
-- 					it doesn't support go to definition
local root_dir_marksman = function (bufnr, cb)
	if vim.b[bufnr].ext_editor then return end -- for temporary external editor from other tools
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	local root = vim.fs.root(bufnr, {
		'.marksman.toml',
		'.git'
	}) or vim.fs.dirname(bufname)
	cb(root)
end
vim.lsp.config('marksman', {
	on_init = function (client)
		-- disable semantic tokens : markview renders links and treesitter highlights markdown.
		-- full-document tokens are re-requested on every change (~3ms per char, ~8ms per `o` on 900 lines)
		client.server_capabilities.semanticTokensProvider = nil

		-- TODO: 1) make header / file list to add link in projects
		-- TODO: 2) implement obsidian's image (ClipboardPaste)

		-- gd : use lspsaga's peek_definition()
		-- ga : code action to make toc
		-- K : use lspsaga's hover
		-- <leader>fs : lsp_symbol, but it will show header lists
		-- 		-- vim.keymap.set('n', '<leader>mw', '<Cmd>Obsidian Workspace<CR>',       {noremap = true, desc = '(Obsidian)switch another workspace'})
		-- 		-- vim.keymap.set('n', '<leader>ms', '<Cmd>Obsidian quick_switch<CR>',    {noremap = true, desc = '(Obsidian)Switch another file'})
		-- 		-- vim.keymap.set('n', '<leader>mn', '<Cmd>Obsidian new<CR>',             {noremap = true, desc = '(Obsidian)Make new obsidian note'})
		-- 		-- vim.keymap.set('n', '<leader>mo', '<Cmd>Obsidian open<CR>',            {noremap = true, desc = '(Obsidian)Open a note in obsidian app'})
		-- 		-- vim.keymap.set('n', '<C-c>',      '<Cmd>Obsidian toggle_checkbox<CR>', {noremap = true, desc = '(Obsidian)Toggle checkbox'})
		--
	end,
	cmd = {'marksman', 'server'},
	filetypes = {'markdown'},
	root_dir = root_dir_marksman,
})


-- #############################################################
-- ####### clangd config
-- #############################################################
local root_dir_clangd = function (bufnr, cb)
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	local root = vim.fs.root(bufnr, {
		'.clangd',
		'.clang-tidy',
		'.clang-format',
		'.compile_commands.json',
		'.compile_flags.txt',
		'.configure.ac',
		'.git'
	}) or vim.fs.dirname(bufname)
	cb(root)
end
---@class ClangdInitializeResult: lsp.InitializeResult
---@field offsetEncoding? string

---@type vim.lsp.Config
vim.lsp.config('clangd', {
	cmd = {'clangd'},
	filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' },
	root_dir = root_dir_clangd,
	capabilities = {
		textDocument = {
			completion = {
				editsNearCursor = true,
			},
		},
		offsetEncoding = { 'utf-8', 'utf-16' },
	},
	---@param init_result ClangdInitializeResult
	on_init = function(client, init_result)
		if init_result.offsetEncoding then
			client.offset_encoding = init_result.offsetEncoding
		end
	end,
	-- on_init = function(client, bufnr)
	-- 	-- check : https://github.com/neovim/nvim-lspconfig/blob/623bcf08d5f9ff4ee3ce2686fa1f1947a045b1a5/lsp/clangd.lua#L65
	--
	-- 	vim.api.nvim_buf_create_user_command(bufnr, 'LspClangdSwitchSourceHeader', function()
	-- 		switch_source_header(bufnr, client)
	-- 	end, { desc = 'Switch between source/header' })
	--
	-- 	vim.api.nvim_buf_create_user_command(bufnr, 'LspClangdShowSymbolInfo', function()
	-- 		symbol_info(bufnr, client)
	-- 	end, { desc = 'Show symbol info' })
	-- end,
})

-- #############################################################
-- ####### neocmakelsp config
-- #############################################################
local root_dir_cmake = function (bufnr, cb)
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	local root = vim.fs.root(bufnr, {
		'.neocmake.toml',
		'build',
		'cmake',
		'.git',
	}) or vim.fs.dirname(bufname)
	cb(root)
end

---@type vim.lsp.Config
vim.lsp.config('neocmake', {
	cmd = {'neocmakelsp', 'stdio'},
	filetypes = { 'cmake' },
	root_dir = root_dir_cmake,
	capabilities = capabilities
})

-- #############################################################
-- ####### makefile-lps config
-- #############################################################
-- 1) Install from `cargo install makefile-lsp`
-- 2) The executable makefile-lsp.exe will be generated, copy this file to stdpath('data')/mason/packages/makefile-lsp/
-- 3) make batch file in stdpath('data')/mason/bin/makefile-lsp.cmd

-- FIXME: installing makefile-lsp manually to mason directory prevent to execute :Mason command
-- FIXME: use other lsp or save other file and set the absolute path in lsp config
local root_dir_makefile = function (bufnr, cb)
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	local root = vim.fs.root(bufnr, {
		'makefile',
		'Makefile',
	}) or vim.fs.dirname(bufname)
	cb(root)
end

---@type vim.lsp.Config
vim.lsp.config('makefile-lsp', {
	cmd = {'makefile-lsp'},
	filetypes = { 'make' },
	root_dir = root_dir_makefile,
	capabilities = capabilities,
})



-- #############################################################
-- ####### lsp enable
-- #############################################################
vim.lsp.enable({
	'lua_ls',
	'matlab-ls',
	-- 'harper-ls',
	'ruff',
	-- 'pyrefly',
	'ty',
	'basedpyright',
	'texlab',
	'json_lsp',
	'marksman',
	'clangd',
	'neocmake',
	-- 'makefile-lsp',
})


-- #############################################################
-- ####### Tips
-- #############################################################
--
-- vim.lsp.get_clients() : get active client list table
-- vim.lsp.get_clients()[1].server_info : server name & version
-- vim.lsp.get_clients()[1]._log_prefix : client name like LSP[texlab]
-- vim.lsp.get_clients()[1].server_capabilities : support server capabilities
-- vim.lsp.get_clients()[1].capabilities : what?
