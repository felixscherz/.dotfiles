return {
	"aaronhallaert/advanced-git-search.nvim",
	dependencies = { "folke/snacks.nvim", "tpope/vim-fugitive" },
	cmd = { "AdvancedGitSearch" },
	keys = {
		{
			"<leader>fG",
			function()
				require("advanced_git_search.snacks.pickers").show_custom_functions()
			end,
			desc = "git search",
		},
	},
	config = function()
		require("advanced_git_search.snacks").setup({
			diff_plugin = "fugitive",
		})
	end,
}
