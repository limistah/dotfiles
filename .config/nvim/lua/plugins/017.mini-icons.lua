---@module "lazy"
---@type LazySpec

-- mini.icons: file/filetype icons used by which-key, fzf-lua, oil and
-- render-markdown. It must be set up (which creates the MiniIcons global)
-- before plugins can detect it, and it stands in for nvim-web-devicons so
-- plugins that only know that API get icons too.
-- See: https://github.com/nvim-mini/mini.icons

return {
	"echasnovski/mini.icons",
	lazy = true,
	opts = {},
	init = function()
		package.preload["nvim-web-devicons"] = function()
			require("mini.icons").mock_nvim_web_devicons()
			return package.loaded["nvim-web-devicons"]
		end
	end,
}
