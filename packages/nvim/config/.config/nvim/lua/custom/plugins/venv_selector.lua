return {
	"linux-cultist/venv-selector.nvim",
	branch = "main",
	dependencies = { "neovim/nvim-lspconfig", "nvim-telescope/telescope.nvim" },
	opts = {
		name = { "venv", ".venv" },
	},
	event = "VeryLazy",
	keys = {
		{
			"<leader>vs",
			"<cmd>:VenvSelect<cr>",
		},
		{
			"<leader>vc",
			"<cmd>:VenvSelectCached<cr>",
		},
	},
}
