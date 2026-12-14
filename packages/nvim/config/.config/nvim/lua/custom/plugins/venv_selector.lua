return {
	"linux-cultist/venv-selector.nvim",
	branch = "main",
	dependencies = { "neovim/nvim-lspconfig", "folke/snacks.nvim" },
	opts = {
		name = { "venv", ".venv" },
		options = { picker = "snacks" },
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
