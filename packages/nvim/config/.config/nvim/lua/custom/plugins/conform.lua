return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	keys = {
		{
			"<leader>cf",
			function()
				require("conform").format({ async = true })
			end,
			desc = "Format buffer",
		},
	},
	opts = {
		formatters_by_ft = {
			lua = { "stylua" },
			python = { "ruff_format", "ruff_organize_imports" },
			javascript = { "prettier" },
			typescript = { "prettier" },
			javascriptreact = { "prettier" },
			typescriptreact = { "prettier" },
			html = { "prettier" },
			css = { "prettier" },
			yaml = { "yamlfmt", "prettier", stop_after_first = true },
			markdown = { "prettier" },
			bzl = { "buildifier" },
			rust = { "rustfmt" },
			nix = { "nixfmt" },
			go = { "goimports", "gofumpt" },
			terraform = { "terraform_fmt" },
			["terraform-vars"] = { "terraform_fmt" },
			json = { "prettierd", "prettier", "jq", stop_after_first = true },
			jsonc = { "prettierd", "prettier", stop_after_first = true },
		},
	},
}
