return {
	"folke/tokyonight.nvim",
	opts = {
		style = "night",
		transparent = true,
		-- transparent = not vim.g.neovide, -- only true if not in Neovide
		terminal_colors = true,
		styles = {
			sidebars = "transparent",
			floats = "transparent",
		},
	},
}
