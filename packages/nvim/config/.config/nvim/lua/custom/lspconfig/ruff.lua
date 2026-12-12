---@type vim.lsp.Config
return {
	root_markers = { "pyproject.toml", "ruff.toml", ".ruff.toml", "setup.py", "setup.cfg", ".git" },
	init_options = {
		settings = {
			format = {
				args = { "--line-length=120" },
			},
			lint = {
				args = { "--line-length=120" },
			},
		},
	},
}
