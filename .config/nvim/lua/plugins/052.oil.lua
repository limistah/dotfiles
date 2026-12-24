---@module "lazy"
---@type LazySpec

-- oil.nvim: edit the filesystem like a buffer.
-- Directories open as ordinary buffers: rename by editing a line, delete with
-- dd, create by typing a new name (end it in / for a directory), move with
-- dd + p. Changes are applied on :w (with a confirmation prompt).
--   -          open the parent directory of the current file
--   <leader>-  open oil in a floating window
--   inside oil: <CR> open, - up a level, _ cwd, g. toggle hidden, g? help
-- Replaces netrw for `nvim .` and :e some/dir.
-- See: https://github.com/stevearc/oil.nvim

return {
	"stevearc/oil.nvim",
	-- Must not be lazy-loaded, or it can't take over directory buffers.
	lazy = false,
	dependencies = { "echasnovski/mini.icons" },
	---@module 'oil'
	---@type oil.SetupOpts
	opts = {
		default_file_explorer = true,
		columns = { "icon" },
		view_options = {
			show_hidden = true,
		},
		skip_confirm_for_simple_edits = false,
		watch_for_changes = true,
	},
	keys = {
		{ "-", "<cmd>Oil<cr>", desc = "Open parent directory (oil)" },
		{
			"<leader>-",
			function()
				require("oil").toggle_float()
			end,
			desc = "Toggle oil (float)",
		},
	},
}
