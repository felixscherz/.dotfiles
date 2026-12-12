return {
	"folke/which-key.nvim",
	config = function()
		vim.o.timeout = true
		vim.o.timeoutlen = 900
		require("which-key").setup()

		local wk = require("which-key")
		wk.add({
			{
				{ "<leader>h", "<cmd>wincmd h<CR>", desc = "window left" },
				{ "<leader>j", "<cmd>wincmd j<CR>", desc = "window down" },
				{ "<leader>k", "<cmd>wincmd k<CR>", desc = "window up" },
				{ "<leader>l", "<cmd>wincmd l<CR>", desc = "window right" },
				{ "<leader>.", ':exe "vertical resize " . (winwidth(0) * 3/2)<CR>', desc = "increase window width" },
				{ "<leader>,", ':exe "vertical resize " . (winwidth(0) * 2/3)<CR>', desc = "decrease window width" },
				{ "<leader>=", ':exe "resize " . (winheight(0) * 3/2)<CR>', desc = "increase window height" },
				{ "<leader>-", ':exe "resize " . (winheight(0) * 2/3)<CR>', desc = "decrease window height" },
				{ "<C-d>", "<C-d>zz", desc = "half page down" },
				{ "<C-u>", "<C-u>zz", desc = "half page up" },
			},
			{
				{ "n", "nzzzv" },
				{ "N", "Nzzzv" },
				{ "J", "mzJ`z" },
				{ "<leader>p", '"_dP', desc = "delete to black hole register before pasting", mode = "x" },
			},
			{ "<leader>u", "<cmd>packadd nvim.undotree | Undotree<CR>", desc = "toggle undotree" },
			{ "<leader>c", group = "code" },
			{ "<leader>d", group = "debug" },
			{ "<leader>f", group = "find" },
			{ "<leader>p", group = "paths / tree" },
		})
	end,
	lazy = false,
}
