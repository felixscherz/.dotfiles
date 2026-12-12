return {
	"nvim-telescope/telescope.nvim",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"aaronhallaert/advanced-git-search.nvim",
		-- `make` must be installed: it builds the native fzf sorter below
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		"davvid/telescope-git-grep.nvim",
		"nvim-telescope/telescope-ui-select.nvim",
	},
	cmd = "Telescope",
	keys = { "<leader>f" },
	opts = {
		defaults = {
			preview = {
				filesize_limit = 5,
			},
		},
		pickers = {
			-- find_files uses `fd` when it is on PATH (faster, respects .gitignore),
			-- falling back to `find`/`rg` otherwise. Install `fd` for best results.
			find_files = {
				hidden = true,
			},
		},
		extensions = {
			advanced_git_search = {
				diff_plugin = "fugitive",
			},
			fzf = {},
			git_grep = {
				regex = "extended",
			},
		},
	},
	init = function()
		-- vim.ui.select (code actions etc.) opens in telescope; the first call loads it,
		-- and loading the ui-select extension replaces this stub
		---@diagnostic disable-next-line: duplicate-set-field
		vim.ui.select = function(...)
			require("telescope")
			return vim.ui.select(...)
		end
	end,
	config = function(_, opts)
		require("telescope").load_extension("advanced_git_search")
		require("telescope").setup(opts)
		require("telescope").load_extension("fzf")
		require("telescope").load_extension("git_grep")
		require("telescope").load_extension("ui-select")
		local wk = require("which-key")
		wk.add({

			{
				"<leader>fG",
				function()
					require("telescope").extensions.advanced_git_search.show_custom_functions()
				end,
				desc = "git search",
			},
			{
				"<leader>fb",
				function()
					require("telescope.builtin").buffers()
				end,
				desc = "search buffers",
			},
			{
				"<leader>ff",
				function()
					require("telescope.builtin").find_files()
				end,
				desc = "find files",
			},
			{
				"<leader>fg",
				function()
					require("telescope.builtin").live_grep()
				end,
				desc = "live grep",
			},
			{
				"<leader>fh",
				function()
					require("telescope.builtin").help_tags()
				end,
				desc = "search tags",
			},
			{
				"<leader>fds",
				function()
					require("telescope.builtin").lsp_document_symbols()
				end,
				desc = "search lsp document symbols",
			},
			{
				"<leader>cs",
				function()
					require("telescope.builtin").lsp_document_symbols()
				end,
				desc = "search lsp document symbols",
			},
			{
				"<leader>gf",
				function()
					-- In virtual buffers (e.g. fugitive://) the buffer's directory
					-- is not a real path, so fall back to vim's cwd to avoid a
					-- "Failed to spawn process: ENOENT" from git.
					local dir = vim.fn.expand("%:p:h")
					if vim.fn.isdirectory(dir) == 0 then
						dir = vim.uv.cwd()
					end
					require("git_grep").live_grep({ cwd = dir })
				end,
				desc = "live git grep",
			},
			{ "<leader>ft", ":Telescope<CR>", desc = "run telescope" },
		})
	end,
}
