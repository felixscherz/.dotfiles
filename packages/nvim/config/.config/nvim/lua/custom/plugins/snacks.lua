return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	keys = {
		-- pickers
		{
			"<leader>ff",
			function()
				Snacks.picker.files({ hidden = true })
			end,
			desc = "find files",
		},
		{
			"<leader>fg",
			function()
				Snacks.picker.grep()
			end,
			desc = "live grep",
		},
		{
			"<leader>fb",
			function()
				Snacks.picker.buffers()
			end,
			desc = "search buffers",
		},
		{
			"<leader>fh",
			function()
				Snacks.picker.help()
			end,
			desc = "search help",
		},
		{
			"<leader>fds",
			function()
				Snacks.picker.lsp_symbols()
			end,
			desc = "search lsp document symbols",
		},
		{
			"<leader>cs",
			function()
				Snacks.picker.lsp_symbols()
			end,
			desc = "search lsp document symbols",
		},
		{
			"<leader>fr",
			function()
				Snacks.picker.resume()
			end,
			desc = "resume last picker",
		},
		{
			"<leader>ft",
			function()
				Snacks.picker.pickers()
			end,
			desc = "list pickers",
		},
		{
			"<leader>gf",
			function()
				-- git grep from the buffer's directory; virtual buffers (e.g. fugitive://)
				-- have no real directory, so fall back to the cwd
				local dir = vim.fn.expand("%:p:h")
				if vim.fn.isdirectory(dir) == 0 then
					dir = vim.uv.cwd()
				end
				Snacks.picker.git_grep({ cwd = dir })
			end,
			desc = "live git grep",
		},
		-- git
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
		-- also takes over vim.ui.select (code actions etc.)
		picker = { enabled = true, ui_select = true },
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
	},
}
