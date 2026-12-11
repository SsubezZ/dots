return {
	"hrsh7th/nvim-cmp",
	event = "InsertEnter",
	opts = function()
		local cmp = require("cmp")

		return {
			experimental = {
				ghost_text = false,
			},
			window = {
				completion = cmp.config.window.bordered(),
				documentation = cmp.config.window.bordered(),
			},
		}
	end,
}
