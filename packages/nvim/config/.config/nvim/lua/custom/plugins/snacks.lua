return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	keys = {
		{
			"<leader>gh",
			function()
				Snacks.gitbrowse()
			end,
			mode = { "n", "v" },
			desc = "open in GitHub",
		},
	},
	---@type snacks.Config
	opts = {
		-- above 1.5 MB: no treesitter, LSP, matchparen or folds
		bigfile = { enabled = true },
		input = { enabled = true },
		indent = {
			enabled = true,
			animate = { enabled = false },
			filter = function(buf)
				local excluded = { "fugitive", "zsh", "git", "neo-tree", "checkhealth", "help", "man", "conf", "" }
				return vim.g.snacks_indent ~= false
					and vim.b[buf].snacks_indent ~= false
					and vim.bo[buf].buftype == ""
					and not vim.tbl_contains(excluded, vim.bo[buf].filetype)
			end,
		},
		zen = {
			toggles = { dim = false },
			win = { height = 0, wo = { number = true } },
		},
	},
	init = function()
		vim.api.nvim_create_user_command("ZenMode", function()
			Snacks.zen()
		end, { desc = "Toggle zen mode" })
	end,
}
