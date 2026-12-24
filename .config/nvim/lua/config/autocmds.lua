-- Utility function to create auto groups
local function augroup(name)
	return vim.api.nvim_create_augroup("my_" .. name, { clear = true })
end

-- Autosource for config files
vim.api.nvim_create_autocmd("BufWritePost", {
	pattern = vim.fn.glob("~/.config/nvim/**/*.lua", true, true),
	command = "source <afile>",
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function()
		vim.opt_local.wrap = true
		vim.keymap.set("n", "k", "gk", { desc = "Go up one line even if it is wrapped" })
		vim.keymap.set("n", "j", "gj", { desc = "Go down one line even if it is wrapped" })
	end,
})

-- Blood: .blood files, with // line comments for `gc`
vim.filetype.add({ extension = { blood = "blood" } })
vim.api.nvim_create_autocmd("FileType", {
	pattern = "blood",
	callback = function()
		vim.bo.commentstring = "// %s"
	end,
})

-- Trim trailing white spaces on save
vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = "*",
	callback = function()
		-- Save the cursor position
		local cursor_pos = vim.api.nvim_win_get_cursor(0)
		-- Remove trailing white spaces
		vim.cmd([[%s/\s\+$//e]])
		-- Restore the cursor position
		vim.api.nvim_win_set_cursor(0, cursor_pos)
	end,
})

-- Highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.highlight.on_yank()
	end,
})

-- Enable cursorline when entering a window
vim.api.nvim_create_autocmd("WinEnter", {
	pattern = "*",
	callback = function()
		vim.wo.cursorline = true
	end,
})

-- Disable cursorline when leaving a window
vim.api.nvim_create_autocmd("WinLeave", {
	pattern = "*",
	callback = function()
		vim.wo.cursorline = false
	end,
})

-- Help window is vertical
vim.api.nvim_create_autocmd("BufWinEnter", {
	pattern = { "*.txt" },
	callback = function()
		if vim.bo.filetype == "help" then
			vim.cmd.wincmd("L")
		end
	end,
})

-- Check if we need to reload the file when it changes
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
	group = augroup("checktime"),
	callback = function()
		vim.cmd.checktime()
	end,
})


-- Show startup time once Neovim has finished starting. lazy.nvim fires
-- LazyVimStarted after UIEnter, when its startup stats are final.
vim.api.nvim_create_autocmd("User", {
	group = augroup("startup_time"),
	pattern = "LazyVimStarted",
	once = true,
	callback = function()
		local stats = require("lazy").stats()
		local ms = math.floor(stats.startuptime * 100 + 0.5) / 100
		vim.notify(
			string.format("⚡ Neovim loaded %d/%d plugins in %.2f ms", stats.loaded, stats.count, ms),
			vim.log.levels.INFO,
			{ title = "Startup" }
		)
	end,
})
