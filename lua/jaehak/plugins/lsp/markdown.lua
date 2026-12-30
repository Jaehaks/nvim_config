return {
{
	-- BUG: it doesn't work with `app = 'webview`, you must use browser
	-- markdown live preview. it needs deno
    "toppair/peek.nvim",
	enabled = false,
    build = "deno task --quiet build:fast",
	keys = {
		{'<leader>mp', function ()
			if require('peek').is_open() then
				require('peek').close()
			else
				require('peek').open()
			end
		end, desc = '[markdown] open browser preview'},
	},
	opts = {
		auto_load = false, -- open live preview whenever you open .md file
		app = 'brave',
		filetype = {'markdown'},
	},
},
{
	"hat0uma/prelive.nvim",
	opts = {},
	cmd = {
		"PreLiveGo",
		"PreLiveReload",
		"PreLiveStatus",
		"PreLiveClose",
		"PreLiveCloseAll",
		"PreLiveLog",
	},
	keys = {
		{'<leader>mp', function ()
			-- there is no public is_open() API, `_server` is nil when the server is not running
			local prelive = require('prelive')
			if prelive._server then
				prelive.close()           -- same as :PreLiveCloseAll
			else
				prelive.preview_buffer(0) -- same as :PreLiveGo
			end
		end, desc = '[markdown] toggle browser preview'},
	}
},
-- 'datsfilipe/md-previewer' : how to use this?
-- 'iamcco/markdown-preview.nvim' : it doesn't work anymore
-- 'brianhuster/live-preview.nvim' : it invokes some error while preview in web browser
{
	"OXY2DEV/markview.nvim",
	ft = {'markdown'},
	init = function ()
		-- disable callout completion of markview for blink.cmp
		vim.g.markview_blink_loaded = true
		-- after b895174 commit, recommends `lazy = false` to load this plugin. because it improve startup time under 5ms.
		-- If you use lazy loading, use `markview.highlights.setup()` to load this.
		-- and if you want to show hidden title of fenced_code_block, use `require('markview').actions.set_query(args.buf)`
		-- After de79a76 commit, `vim.g.markview_lazy_loaded` is supports to lazy load to do all these things
		vim.g.markview_lazy_loaded = true
	end,
	opts = {
		preview = {
			hybrid_modes         = {'n'}, -- disable conceal specific region under cursor
			linewise_hybrid_mode = true,  -- apply hybrid mode with line-wise not block-wise
			max_buf_lines        = 100, -- render partial range above max_buf_lines file to reduce rendering time (default 1000)
		},
		html = {
			container_elements = {
				["^u$"] = { -- underline
					on_node = { hl_group = "@markup.underline" },
				},
			}
		},
		markdown = {
			headings = {
				heading_1 ={
					style = "label", sign = "", sign_hl = "", align = "center",
					padding_left = "╾────────────────╴ ", padding_right = " ╶────────────────╼",
					icon = "[%d] ", hl = "markdownH1",
				},
				heading_2 = { style = "icon", sign = "", sign_hl = "", icon = "[%d.%d] ", hl = "MarkviewHeading2",},
				heading_3 = { style = "icon", sign = "", sign_hl = "", icon = "[%d.%d.%d] ", hl = "MarkviewHeading3",},
				heading_4 = { style = "icon", sign = "", sign_hl = "", icon = "[%d.%d.%d.%d] ", hl = "MarkviewHeading4",},
				heading_5 = { style = "icon", sign = "", sign_hl = "", icon = "[%d.%d.%d.%d.%d] ", hl = "MarkviewHeading5",},
				heading_6 = { style = "icon", sign = "", sign_hl = "", icon = "[%d.%d.%d.%d.%d.%d] ", hl = "MarkviewHeading6",},
			},
			code_blocks = {
				style = 'block', -- only highlight behind code region, not all
				label_direction = 'left',
				pad_amount = 0,  -- turn off left indentation
				sign = false,    -- turn off icon in signcolumn
			},
			horizontal_rules = { -- horizontal line pattern '---'
				parts = {
					{
						type = "repeating",
						repeat_amount = function ()
							return vim.o.columns; -- repeat to whole column
						end,
						text = "━",
						hl = "MarkviewGradient9"
					}
				}
			},
			list_items = {
				marker_minus       = { add_padding = false, text = '' }, -- When using '-'
				marker_plus        = { add_padding = false, },            -- When using '+'
				marker_star        = { add_padding = false, },            -- When using '*'
				marker_dot         = { add_padding = false, },            -- When using '.'
				marker_parenthesis = { add_padding = false, },            -- When using '1), 2)'
			},
			block_quotes = {
				["ANSWER"]    = { hl = "MarkviewBlockQuoteAnswer",    preview = " Answer",    title = true, icon = "", border = "▋" },
				["ABSTRACT"]  = { hl = "MarkviewBlockQuoteAbstract",  preview = "󱉫 Abstract",  title = true, icon = "󱉫", },
				["SUMMARY"]   = { hl = "MarkviewBlockQuoteSummary",   preview = "󱉫 Summary",   title = true, icon = "󱉫", },
				["TLDR"]      = { hl = "MarkviewBlockQuoteTldr",      preview = "󱉫 Tldr",      title = true, icon = "󱉫", },
				["TODO"]      = { hl = "MarkviewBlockQuoteTodo",      preview = " Todo",      title = true, icon = "", },
				["INFO"]      = { hl = "MarkviewBlockQuoteInfo",      preview = " Info",      title = true, icon = "", },
				["NOTE"]      = { hl = "MarkviewBlockQuoteNote",      preview = "󰋽 Note",      title = true, icon = "󰋽", },
				["SUCCESS"]   = { hl = "MarkviewBlockQuoteNote",      preview = "󰗠 Success",   title = true, icon = "󰗠", },
				["CHECK"]     = { hl = "MarkviewCheckboxChecked",     preview = "󰗠 Check",     title = true, icon = "󰗠", },
				["DONE"]      = { hl = "MarkviewCheckboxChecked",     preview = "󰗠 Done",      title = true, icon = "󰗠", },
				["HINT"]      = { hl = "MarkviewBlockQuoteHint",      preview = " Hint",      title = true, icon = "", },
				["TIP"]       = { hl = "MarkviewBlockQuoteTip",       preview = " Tip",       title = true, icon = "", },
				["QUESTION"]  = { hl = "MarkviewBlockQuoteQuestion",  preview = "󰋗 Question",  title = true, icon = "󰋗", },
				["HELP"]      = { hl = "MarkviewBlockQuoteHelp",      preview = "󰋗 Help",      title = true, icon = "󰋗", },
				["FAQ"]       = { hl = "MarkviewBlockQuoteFAQ",       preview = "󰋗 Faq",       title = true, icon = "󰋗", },
				["ATTENTION"] = { hl = "MarkviewBlockQuoteAttention", preview = " Attention", title = true, icon = "", },
				["WARNING"]   = { hl = "MarkviewBlockQuoteWarning",   preview = " Warning",   title = true, icon = "", },
				["FAILURE"]   = { hl = "MarkviewBlockQuoteFail",      preview = "󰅙 Failure",   title = true, icon = "󰅙", },
				["FAIL"]      = { hl = "MarkviewBlockQuoteFail",      preview = "󰅙 Fail",      title = true, icon = "󰅙", },
				["MISSING"]   = { hl = "MarkviewBlockQuoteMissing",   preview = "󰅙 Missing",   title = true, icon = "󰅙", },
				["DANGER"]    = { hl = "MarkviewBlockQuoteDanger",    preview = " Danger",    title = true, icon = "", },
				["ERROR"]     = { hl = "MarkviewBlockQuoteError",     preview = " Error",     title = true, icon = "", },
				["BUG"]       = { hl = "MarkviewBlockQuoteBug",       preview = " Bug",       title = true, icon = "", },
				["CAUTION"]   = { hl = "MarkviewBlockQuoteCaution",   preview = "󰳦 Caution",   title = true, icon = "󰳦", },
				["EXAMPLE"]   = { hl = "MarkviewBlockQuoteExample",   preview = "󱖫 Example",   title = true, icon = "󱖫", },
				["QUOTE"]     = { hl = "MarkviewBlockQuoteQuote",     preview = " Quote",     title = true, icon = "", },
				["CITE"]      = { hl = "MarkviewBlockQuoteCite",      preview = " Cite",      title = true, icon = "", },
				["IMPORTANT"] = { hl = "MarkviewBlockQuoteImportant", preview = " Important", title = true, icon = "", },
			}
		},
		markdown_inline = {
			highlights = { -- pattern "==word=="
				padding_left = "",
				padding_right = "",
				default = { hl = "MarkviewHighlights" }
			},
			checkboxes = {
				checked   = { text = "", hl = "MarkviewCheckboxChecked", scope_hl = false },
				unchecked = { text = "", hl = "MarkviewCheckboxUnchecked", scope_hl = false},
				["-"]     = { text = "󱋭", hl = "MarkviewCheckboxCancelled", scope_hl =  "MarkviewCheckboxCancelled"},
			},
			emoji_shorthands = { enable = false, },
			images = {
				["%.png$"] = { icon = "󰥶 "},
				["%.jpg$"] = { icon = "󰥶 "},
				["%.gif$"] = { icon = " "},
			},
			internal_links = {}, -- pattern "[[#title]]", internal link in current file
			uri_autolinks  = {}, -- pattern "<https://example.com>", direct link without link name
		},
		latex = { enable = true, }, -- $ $ for inline rendering / $$ $$ for block rendering in markdown file (not .tex)
		typst = { enable = false, },
		yaml  = { enable = false, }
	},
	config = function (_, opts)
		-- set highlights
		-- It needs to call in `config` field to overwrite. not `init` field.
		vim.api.nvim_set_hl(0, "@markup.italic",             {fg = '#3DC5DA', italic = true})
		vim.api.nvim_set_hl(0, "@markup.strong",             {fg = '#E39AA6', bold = true})
		vim.api.nvim_set_hl(0, "@markup.strikethrough",      {fg = '#999999', strikethrough = true})
		vim.api.nvim_set_hl(0, "@markup.underline",          {underline = true})
		vim.api.nvim_set_hl(0, "MarkviewHighlights",         {fg = '#f2ed5e', bg = '#1a190c'} ) -- "== text =="
		vim.api.nvim_set_hl(0, "MarkviewListItemMinus",      {fg = '#F68C6B'} )
		vim.api.nvim_set_hl(0, "MarkviewListItemPlus",       {fg = '#b1c61c'} )
		vim.api.nvim_set_hl(0, "MarkviewListItemStar",       {fg = '#00d1dd'} )
		vim.api.nvim_set_hl(0, 'MarkviewCheckboxCancelled',  {fg = '#999999'})
		vim.api.nvim_set_hl(0, 'MarkviewPalette1Sign',       {link = 'markdownH1'})
		vim.api.nvim_set_hl(0, 'MarkviewHeading2',       	 {fg = '#FFCC00', bg = '#332a00'})
		vim.api.nvim_set_hl(0, 'MarkviewHeading3',       	 {fg = '#FF69B4', bg = '#1f0a15'})
		vim.api.nvim_set_hl(0, 'MarkviewHeading4',       	 {fg = '#00BFFF', bg = '#00151e'})
		vim.api.nvim_set_hl(0, 'MarkviewHeading5',       	 {fg = '#9932CC', bg = '#0e0018'})
		vim.api.nvim_set_hl(0, 'MarkviewHeading6',       	 {fg = '#b386ff', bg = '#0a001a'})
		vim.api.nvim_set_hl(0, '@markup.heading.1.markdown', {link = 'markdownH1'}) -- heading highlights in insert mode
		vim.api.nvim_set_hl(0, '@markup.heading.2.markdown', {link = 'MarkviewHeading2'})
		vim.api.nvim_set_hl(0, '@markup.heading.3.markdown', {link = 'MarkviewHeading3'})
		vim.api.nvim_set_hl(0, '@markup.heading.4.markdown', {link = 'MarkviewHeading4'})
		vim.api.nvim_set_hl(0, '@markup.heading.5.markdown', {link = 'MarkviewHeading5'})
		vim.api.nvim_set_hl(0, '@markup.heading.6.markdown', {link = 'MarkviewHeading6'})

		-- colorscheme of callouts.
		-- markview's color are changed often. consistence is needed.
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteDefault',   {link = 'Normal'}) -- default block quote color

		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteAnswer',    {fg = '#FE86D8'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteAbstract',  {fg = '#ff49b4'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteSummary',   {fg = '#FFc0cb'})

		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteNote',      {fg = '#00ced1'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteInfo',      {fg = '#56B6C2'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteTodo',      {fg = '#61afef'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteTldr',      {fg = '#4a8588'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteHint',      {fg = '#1e90ff'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteTip',       {fg = '#7fffd4'})

		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteAttention', {fg = '#50fa7b'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteQuestion',  {fg = '#82c91e'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteHelp',      {fg = '#3cb371'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteFAQ',       {fg = '#abdadc'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteCite',      {fg = '#bbe986'})

		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteCheck',     {fg = '#ffd700'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteWarning',   {fg = '#ffff00'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteCaution',   {fg = '#f9f5a6'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteImportant', {fg = '#ff9900'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteExample',   {fg = '#cc5500'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteQuote',     {fg = '#daa520'})

		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteFail',      {fg = '#A52A2A'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteMissing',   {fg = '#FF6984'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteDanger',    {fg = '#FF0000'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteError',     {fg = '#CC3333'})
		vim.api.nvim_set_hl(0, 'MarkviewBlockQuoteBug',       {fg = '#800000'})


		require('markview').setup(opts)
	end
},
-- without any lsp, default filetype detector support syntax highlighting
-- treesitter-markdown make using conceal possible. but it is not perfect
	-- without headlines.nvim, It confused to discern code block and link => I turned of conceal of markdown
-- mkdnflow.nvim : main function is link and table editing
		-- 1) pros: it can access and make link with <CR>, it will be convenient reading README.md
		-- 2) pros : increase / decrease heading
		-- 3) cons: it support auto indent numbering / but :MkdnUpdateNumbering cannot update like autolist.nvim
		--			=> use autolist.nvim and disable function about list item of mkdnflow
		-- 4) cons : conceal is not perfect. but treesitter cannot conceal without link
		-- mkdnflow is very functional, it seems to be well-used for creating tables and links.
		-- but for me, these are too much, so I disable lots of functions
-- tadmccorkle/markdown.nvim : I didn't use toc and shortcut usually. toc is feature of note taking plugins too
--'AntonVanAssche/md-headers.nvim' : make toc list to navigate. it is replaced by markdown.nvim
		-- it needs long load time
--'ixru/nvim-markdown' : It dose not have recalculating number list
--'OXY2DEV/markview.nvim' : default highlight is poor, if I set any configuration, it doesn't work all
--						  : it seems more faster than render-markdown.nvim. and it highlights correctly
--						  although screen is moved and the first marks are not shown.
--					 pros: (over render-markdown)
--					     1. supports latex / html marker
--					     2. supports more customizable heading style
--					     3. rendering speed is fast because it render only current view, not
--					        file
--					     4. it render correclty even though marker doesn't be shown in the
--					        screen. it remains highlight when I move cursor to right
--					 cons:
--					     1. anti-conceal speed of linewise hybrid mode is slow
-- roodolv/markdown-toggle : autolist.nvim has more feature, but it has some bug about indent
-- 							I think after using mcauley-penny/autolist.nvim, this problem is gone
-- bullets-vim/bullets.nvim : it does not work in neovim
-- gaoDean/autolist.nvim : sometimes, it makes indent problem when I put indent in front of word at the beginning line
-- 						   when I enter TAB, indent is inserted after first character of the word.
-- 						   It is a big reason of why I migrate to other plugin
-- 						   It is replaced by Jaehaks/md-utility.nvim
{
	-- editing fenced code block using treesitter
	'Jaehaks/nvim-FeMaco.lua',
	branch = 'development',
	keys = {
		{'<leader>mc', function () require('femaco.edit').edit_code_block() end, noremap = true, desc = 'Edit code block'},
	},
	opts = {

	},
},
-- nuhakala/nvim-simple-tables : not work table align
-- timantipov/md-table-tidy.nvim : it doesn't support main branch of treesitter
-- SCJangra/table-nvim : It has some bug that the key map doesn't loaded before we open keymap browser. I don't know why
-- 						 It has large startup time.
{
	'yousefhadder/markdown-plus.nvim',
	ft = 'markdown',
	opts = {
		features = {
			list_management = false, -- use md-utility
			text_formatting = false, -- use md-utility
			thematic_break  = false,
			headers_toc     = false, -- use marksman
			links           = false, -- use md-utility
			images          = false, -- use md-utility
			quotes          = false, -- use luasnip
			callouts        = false, -- use luasnip
			code_block      = false, -- use luasnip
			html_block_awareness = false,
			table           = true,  -- default: true (table creation & editing)
			footnotes       = true,  -- default: true (footnote insertion/navigation/listing)
		},
		keymaps = {
			enabled = false, -- disable global keymaps
		},
		table = {
			auto_format = false,
			default_alignment = 'left',
			confirm_destructive = false, -- don't ask confirm message
			keymaps = { -- use user defined key
				enabled = false,
				insert_mode_navigation = false, -- Alt + hjkl
			}
		},
		footnotes = {
			section_header = "Footnotes",  -- default: "Footnotes"  header for footnotes section
			confirm_delete = false,         -- default: true  confirm before deleting footnotes
		},
	},
	config = function(_, opts)
		local table_nav = require('markdown-plus.table.navigation')
		local parser = require("markdown-plus.table.parser")
		local formatter = require("markdown-plus.table.format")
		require('markdown-plus').setup(opts)


		-- Fallback processing function
		---@param nav_func function
		---@param fallback_key string
		local function make_nav_mapping(nav_func, fallback_key)
			return function()
				local success = nav_func()
				if not success then
					-- Not in table or at boundary, use default behavior
					local key = vim.api.nvim_replace_termcodes(fallback_key, true, false, true)
					vim.api.nvim_feedkeys(key, "n", false)
				end
			end
		end

		-- key mapping wrapper for table
		local function make_table_map(lhs, rhs_suffix, desc)
			vim.keymap.set('n', lhs, "<Plug>(MarkdownPlusTable" .. rhs_suffix .. ")",
			{buf = 0, silent = true, desc = '[Table] ' .. desc})
		end
		-- key mapping wrapper for footnote
		local function make_footnote_map(lhs, rhs_suffix, desc)
			vim.keymap.set("n", lhs, "<Plug>(MarkdownPlusFootnote" .. rhs_suffix .. ")",
			{buf = 0, silent = true, desc = '[Footnote] ' .. desc})
		end

		-- key map setting
		local User_MarkPlus = vim.api.nvim_create_augroup('User_MarkPlus', {clear = true})
		vim.api.nvim_create_autocmd('FileType',{
			group = User_MarkPlus,
			pattern = {'markdown'},
			callback = function (args)
				-- ///////////// navigation ////////////////////
				-- set table cell cursor movement key
				vim.keymap.set('i', '<A-h>', make_nav_mapping(table_nav.move_left, '<Left>'),
				{buf = 0, silent = true, desc = '[Table] Go to <Left> cell in insert mode'})
				vim.keymap.set('i', '<A-l>', make_nav_mapping(table_nav.move_right, '<Right>'),
				{buf = 0, silent = true, desc = '[Table] Go to <Right> cell in insert mode'})
				vim.keymap.set('i', '<A-j>', make_nav_mapping(table_nav.move_up, '<Up>'),
				{buf = 0, silent = true, desc = '[Table] Go to <Up> cell in insert mode'})
				vim.keymap.set('i', '<A-k>', make_nav_mapping(table_nav.move_down, '<Down>'),
				{buf = 0, silent = true, desc = '[Table] Go to <Down> cell in insert mode'})

				-- ///////////// table ////////////////////
				-- creation / formatting
				make_table_map('<leader>mt',  'Create',                'Create new table')
				-- make_table_map('<leader>tf',  'format',                'Format table') -- replaced with autocmd

				-- row operation can be replaced with 'yy', 'p'
				-- column operation
				make_table_map('<A-C-l>',     'InsertColumnRight',   'Insert column right')
				make_table_map('<A-C-h>',     'InsertColumnLeft',    'Insert column left')
				make_table_map('<leader>tdc', 'DeleteColumn',         'Delete column')
				make_table_map('<leader>tyc', 'DuplicateColumn',      'Duplicate column')
				make_table_map('<leader>tmh', 'MoveColumnLeft',      'Move column left')
				make_table_map('<leader>tml', 'MoveColumnRight',     'Move column right')

				-- cell operation
				make_table_map('<leader>ta',  'ToggleCellAlignment', 'Toggle cell alignment(left/center/right)')
				make_table_map('<leader>tc',  'ClearCell',            'Clear cell contents')

				-- advanced
				make_table_map('<leader>tt',  'Transpose',             'Transpose table')
				make_table_map('<leader>tsa', 'SortAscending',        'Sort table by column (ascending)')
				make_table_map('<leader>tsd', 'SortDescending',       'Sort table by column (descending)')
				make_table_map('<leader>tvc', 'ToCSV',                'Convert table to csv')
				make_table_map('<leader>tvt', 'FromCSV',              'Convert csv to table')

				-- auto table formatting
				vim.api.nvim_create_autocmd('InsertLeave', {
					group = User_MarkPlus,
					buf = args.buf,
					callback = function()
						local table_info = parser.get_table_at_cursor()
						if table_info then
							formatter.format_table(table_info)
						end
					end
				})

				-- ///////////// footnote ////////////////////
				make_footnote_map('<leader>mfi', 'Insert',         'Insert')
				make_footnote_map('<leader>mfe', 'Edit',           'Edit')
				make_footnote_map('<leader>mfd', 'Delete',         'Delete')
				make_footnote_map('<leader>mfg', 'GotoDefinition', 'Go to Definition')
				make_footnote_map('<leader>mfr', 'GotoReference',  'Go to Reference')
				make_footnote_map('<leader>mfn', 'Prev',           'Go to Prev')
				make_footnote_map('<leader>mfp', 'Next',           'Go to Next')
				make_footnote_map('<leader>mfl', 'List',           'Show list')
			end
		})


	end
},
{
	'Jaehaks/md-utility.nvim',
	ft = {'markdown', 'text'},
	opts = {
		file_picker = {
			ignore = {
				'.git/',
				'node_modules/',
				'.obsidian/',
				'.marksman.toml',
			}
		},
		paste = {
			image_path = function (ctx)
				return ctx.cur_dir .. vim.fn.expand('%:t:r')
			end
		}
	},
	config = function (_, opts)
		local md = require('md-utility')
		md.setup(opts)

		local User_markdown = vim.api.nvim_create_augroup('User_markdown', {clear = true})
		vim.api.nvim_create_autocmd('FileType',{
			group = User_markdown,
			pattern = {'markdown', 'text'},
			callback = function ()
				-- set keymaps only once per buffer. FileType is invoked again when the file which is edited externally is reloaded (:e, checktime),
				-- and then <Tab>, <S-Tab>, <CR> of blink.cmp are overridden because blink.cmp doesn't set them again.
				if vim.b.md_utility_mapped then return end
				vim.b.md_utility_mapped = true

				vim.keymap.set({'n'}, 'gf', md.follow_link, {buf = 0, noremap = true, desc = 'follow link(image,url,file)'})
				vim.keymap.set('n', '<leader>ml', md.link_picker, {buf = 0, desc = 'show linklist'})
				vim.keymap.set({'n', 'i', 'v'}, '<M-e>', function() md.file_picker('wiki') end, {buf = 0, desc = 'show linklist'})
				vim.keymap.set({'n', 'v'}, 'P', function() md.clipboard_paste('markdown') end, {buf = 0, noremap = true, desc = 'Clipbaord paste'})

				-- autolist <CR>
				vim.keymap.set({'i'}, '<CR>', 	function()
					md.autolist_cr(true)
				end,  {buf = 0, noremap = true, desc = '<CR> with autolist mark'})

				-- without autolist <M-CR>
				vim.keymap.set({'i'}, '<M-CR>', function()
					md.autolist_cr(false)
				end, {buf = 0, noremap = true, desc = '<CR> without autolist mark but add indent'})

				-- autolist o
				vim.keymap.set({'n'}, 'o', 	function()
					md.autolist_o(true)
				end,  {buf = 0, noremap = true, desc = '"o" with autolist mark'})

				-- autolist tab
				vim.keymap.set({'i'}, '<TAB>', 	function()
					md.autolist_tab(false)
				end,  {buf = 0, noremap = true, desc = '<TAB> with autolist mark'})

				-- reverse autolist tab
				vim.keymap.set({'i'}, '<S-TAB>', function()
					md.autolist_tab(true)
				end,  {buf = 0, noremap = true, desc = '<S-TAB> with autolist mark'})

				-- recalculate list markers
				vim.keymap.set({'n'}, '<leader>mr', function()
					md.autolist_recalculate()
				end,  {buf = 0, noremap = true, desc = 'recalculate list numbering'})

				-- recalculate list markers
				vim.keymap.set({'n', 'i'}, '<C-c>', function()
					md.autolist_checkbox()
				end,  {buf = 0, noremap = true, desc = 'surround checkbox'})

				vim.keymap.set('v', '<leader>mb', function () md.addstrong('**') end, {buf = 0, desc = 'Enclose with **(bold)'})
				vim.keymap.set('v', '<leader>mh', function () md.addstrong('==') end, {buf = 0, desc = 'Enclose with ==(highlight)'})
				vim.keymap.set('v', '<leader>ms', function () md.addstrong('~~') end, {buf = 0, desc = 'Enclose with ~~(strikethrough)'})
				vim.keymap.set('v', '<leader>mu', function () md.addstrong('<u>') end, {buf = 0, desc = 'Enclose with <u>(underline)'})
				vim.keymap.set('v', '<leader>mm', function () md.addstrong('<mark>') end, {buf = 0, desc = 'Enclose with <mark>(mark highlight)'})
				vim.keymap.set('v', '<leader>m=', function () md.addstrong('<sup>') end, {buf = 0, desc = 'Enclose with <sup>(sup highlight)'})
				vim.keymap.set('v', '<leader>m-', function () md.addstrong('<sub>') end, {buf = 0, desc = 'Enclose with <sub>(sub highlight)'})
				vim.keymap.set('n', '<leader>mi', function () md.preview_image() end, {buf = 0, desc = 'Show preview image of link under cursor'})
				-- Don't remap to <C-m>, it synchronize with <CR>
			end
		})
	end
},
}
-- dburian/cmp-markdown-link : for current directory file link,  cmp-path is more useful (it allow fuzzy search)
-- HakonHarnes/img-clip.nvim : it replaced with obisidian.nvim's paste function.
-- 'allaman/emoji.nvim' : it is replaced with
