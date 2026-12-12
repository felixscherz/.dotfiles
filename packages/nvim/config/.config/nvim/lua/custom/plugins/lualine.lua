return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	lazy = false,
	opts = {
		options = {
			theme = "tokyonight",
			globalstatus = true,
		},
		sections = {
			lualine_c = { "lsp_status" },
		},
	},
}
