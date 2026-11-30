-- Omarchy's Tokyo Night theme for nvim (omacom/omarchy v4.5.0
-- themes/tokyo-night/neovim.lua). On macOS ./install links it as
-- lua/plugins/theme.lua; on Omarchy that link points at the live theme.

return {
	{
		"folke/tokyonight.nvim",
		priority = 1000,
	},
	{
		"LazyVim/LazyVim",
		opts = {
			colorscheme = "tokyonight-night",
		},
	},
}
