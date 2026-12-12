-- Neovim's defaults already map grn, gra, grr, gri, gO, K, <C-s> (insert) and [d / ]d;
-- these are the mappings on top of them.
local function lsp_keymaps(bufnr)
	local function map(mode, lhs, rhs, desc)
		vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
	end
	map("n", "gD", vim.lsp.buf.declaration, "go to declaration")
	map("n", "gd", vim.lsp.buf.definition, "go to definition")
	map("n", "<leader>gd", vim.lsp.buf.type_definition, "go to type definition")
	map("n", "gi", vim.lsp.buf.implementation, "go to implementation")
	map("n", "gr", vim.lsp.buf.references, "references")
	map("n", "<leader>re", vim.lsp.buf.references, "references")
	map({ "n", "i" }, "<C-k>", vim.lsp.buf.signature_help, "signature help")
	map("n", "<leader>rn", vim.lsp.buf.rename, "rename")
	map("n", "<leader>ca", vim.lsp.buf.code_action, "code action")
	map("n", "<leader>ic", vim.lsp.buf.incoming_calls, "incoming calls")
	map("n", "<leader>ws", vim.lsp.buf.workspace_symbol, "workspace symbols")
	map("n", "[d", function()
		vim.diagnostic.jump({ count = -1, float = true })
	end, "previous diagnostic")
	map("n", "]d", function()
		vim.diagnostic.jump({ count = 1, float = true })
	end, "next diagnostic")
	map("n", "gl", vim.diagnostic.open_float, "line diagnostics")
	map("n", "<leader>q", vim.diagnostic.setloclist, "diagnostics to loclist")
	map("n", "<leader>ih", function()
		vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
	end, "toggle inlay hints")
end

local function on_attach(client, bufnr)
	if client:supports_method("textDocument/documentHighlight", bufnr) then
		local group = vim.api.nvim_create_augroup("custom_lsp_document_highlight_" .. bufnr, { clear = true })
		vim.api.nvim_create_autocmd("CursorHold", {
			group = group,
			buffer = bufnr,
			callback = vim.lsp.buf.document_highlight,
			desc = "Document Highlight",
		})
		vim.api.nvim_create_autocmd("CursorMoved", {
			group = group,
			buffer = bufnr,
			callback = vim.lsp.buf.clear_references,
			desc = "Clear All the References",
		})
	end

	lsp_keymaps(bufnr)
	vim.bo[bufnr].formatexpr = "v:lua.require'conform'.formatexpr()"
end

return {
	"neovim/nvim-lspconfig",
	event = { "BufReadPost", "BufNewFile" },
	dependencies = { "b0o/schemastore.nvim", "mason-org/mason-lspconfig.nvim", "saghen/blink.cmp" },
	config = function()
		require("neoconf").setup()

		vim.diagnostic.config({
			virtual_text = true,
			update_in_insert = false,
			underline = true,
			signs = {
				text = {
					[vim.diagnostic.severity.ERROR] = "",
					[vim.diagnostic.severity.WARN] = "",
					[vim.diagnostic.severity.HINT] = "",
					[vim.diagnostic.severity.INFO] = "",
				},
			},
			severity_sort = true,
			float = {
				focusable = false,
				style = "minimal",
				source = true,
				header = "",
				prefix = "",
			},
		})

		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("custom_lsp_attach", { clear = true }),
			callback = function(ev)
				local client = vim.lsp.get_client_by_id(ev.data.client_id)
				if client then
					on_attach(client, ev.buf)
				end
			end,
		})

		-- silence Server cancelled the request warning that happens with rust_analyzer: https://github.com/neovim/neovim/issues/30985#issuecomment-2447329525
		for _, method in ipairs({ "textDocument/diagnostic", "workspace/diagnostic" }) do
			local default_diagnostic_handler = vim.lsp.handlers[method]
			vim.lsp.handlers[method] = function(err, result, context, _config)
				if err ~= nil and err.code == -32802 then
					return
				end
				return default_diagnostic_handler(err, result, context, _config)
			end
		end

		local servers = {
			"lua_ls",
			"basedpyright",
			"ty",
			"jsonls",
			"rust_analyzer",
			"ruff",
			"yamlls",
			"bashls",
			"clangd",
			"ansiblels",
			"jdtls",
			"terraformls",
			"autotools_ls",
			"starpls",
			"gopls",
			"cmake",
			"ts_ls",
			"kotlin_lsp",
			"svelte",
		}

		-- only keep servers whose host tool (npm/go/python3/unzip) is present, so a
		-- fresh box neither fails to install nor tries to enable e.g. gopls without Go.
		local available_servers = require("custom.mason_requirements").filter(servers)

		require("mason-lspconfig").setup({
			ensure_installed = available_servers,
			automatic_enable = false,
		})

		-- servers mason cannot install (e.g. nil has no mason package); they come from
		-- the system (nix profile) and are enabled only when their executable is on PATH.
		local system_servers = {
			nil_ls = "nil",
		}
		for server, executable in pairs(system_servers) do
			if vim.fn.executable(executable) == 1 then
				table.insert(available_servers, server)
			end
		end

		-- basedpyright by default, ty with NVIM_USE_TY=1
		local skip = vim.env.NVIM_USE_TY == "1" and "basedpyright" or "ty"

		-- blink.cmp sets completion capabilities for every server through vim.lsp.config("*")
		for _, server in ipairs(available_servers) do
			if server ~= skip then
				local ok, server_opts = pcall(require, "custom.lspconfig." .. server)
				if ok then
					vim.lsp.config(server, server_opts)
				end
				vim.lsp.enable(server)
			end
		end
	end,
}
