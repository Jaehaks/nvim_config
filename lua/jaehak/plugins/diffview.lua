return {
{
	'sindrets/diffview.nvim',
	keys = {
		{'<leader>gd', '<Cmd>DiffviewOpen<CR>', desc = 'open Diffview of .git with HEAD~1'}
	},
	opts = function ()
		local actions = require('diffview.actions')
		return {
			view = {
				default = {
					layout = 'diff2_vertical',
				}
			},
			keymaps = {
				view = {
					{'n', 'q', actions.close}
				},
				file_panel = {
					{'n', 'j', actions.prev_entry , {silent = true}},
					{'n', 'k', actions.next_entry , {silent = true}},
					{'n', 'q', function()
						actions.close()		-- close panel
						actions.close()		-- close view
					end, {silent = true}},
				}
			}
		}
	end,
},
{
	"martindur/zdiff.nvim",
	cmd = "Zdiff",
	keys = {
		{ "<leader>zd", function () require('zdiff').open() end, desc = "Zdiff (vs HEAD)" },
	},
	-- zdiff doesn't use setup() anymore (setup()/opts are ignored with warning).
	-- keymaps must be set in FileType autocmd of 'zdiff' buffer
	config = function ()
		-- change highlights
		local highlights = {
			DiffAdd    = { bg = "#2a4d4d"},
			DiffDelete = { bg = "#5f243a"},
		}
		for group, settings in pairs(highlights) do
			vim.api.nvim_set_hl(0, group, settings)
		end

		vim.api.nvim_create_autocmd('FileType', {
			group = vim.api.nvim_create_augroup('User_Zdiff', { clear = true }),
			pattern = 'zdiff',
			callback = function (args)
				local opts = { buf = args.buf, silent = true }
				vim.keymap.set('n', '<CR>', '<Cmd>ZdiffOpen<CR>', opts)     -- open file
				vim.keymap.set('n', '<Tab>', '<Cmd>ZdiffToggle<CR>', opts)  -- toggle fold
				vim.keymap.set('n', 'R', '<Cmd>ZdiffRefresh<CR>', opts)     -- refresh
				vim.keymap.set('n', 'q', '<Cmd>bdelete<CR>', opts)          -- close
				vim.keymap.set('n', 'm', function ()                        -- toggle mode (vs HEAD) to (vs main)
					if vim.b.zdiff.base == '' then
						vim.cmd('Zdiff main')
					else
						vim.cmd('Zdiff')
					end
				end, opts)
			end,
		})
	end
}
}

-- zdiff.nvim : It shows git diff without splitting window, It would be nice.
-- 				But It doesn't support showing git diff staged/unstaged separately yet
