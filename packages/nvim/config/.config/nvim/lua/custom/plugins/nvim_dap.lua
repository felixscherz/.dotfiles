local function dap(fn, ...)
	local args = { ... }
	return function()
		require("dap")[fn](unpack(args))
	end
end

local function dapui(fn)
	return function()
		require("dapui")[fn]()
	end
end

return {
	"mfussenegger/nvim-dap",
	dependencies = {
		"theHamsta/nvim-dap-virtual-text",
		"rcarriga/nvim-dap-ui",
		"mfussenegger/nvim-dap-python",
		"leoluz/nvim-dap-go",
		"jbyuki/one-small-step-for-vimkind",
		"nvim-neotest/nvim-nio",
	},
	keys = {
		{ "<leader>dR", dap("run_to_cursor"), desc = "Run to Cursor" },
		{
			"<leader>dE",
			function()
				require("dapui").eval(vim.fn.input("[Expression] > "))
			end,
			desc = "Evaluate Input",
		},
		{
			"<leader>dC",
			function()
				require("dap").set_breakpoint(vim.fn.input("[Condition] > "))
			end,
			desc = "Conditional Breakpoint",
		},
		{ "<leader>dU", dapui("toggle"), desc = "Toggle UI" },
		{ "<leader>db", dap("step_back"), desc = "Step Back" },
		{ "<leader>dc", dap("continue"), desc = "Continue" },
		{ "<leader>dd", dap("disconnect"), desc = "Disconnect" },
		{ "<leader>de", dapui("eval"), desc = "Evaluate" },
		{ "<leader>dg", dap("session"), desc = "Get Session" },
		{
			"<leader>dh",
			function()
				require("dap.ui.widgets").hover()
			end,
			desc = "Hover Variables",
		},
		{
			"<leader>dS",
			function()
				local widgets = require("dap.ui.widgets")
				widgets.centered_float(widgets.scopes)
			end,
			desc = "Scopes",
		},
		{ "<leader>di", dap("step_into"), desc = "Step Into" },
		{ "<leader>do", dap("step_over"), desc = "Step Over" },
		{ "<leader>dp", dap("pause"), desc = "Pause" },
		{ "<leader>dq", dap("terminate"), desc = "Quit" },
		{
			"<leader>dr",
			function()
				require("dap").repl.toggle()
			end,
			desc = "Toggle Repl",
		},
		{ "<leader>ds", dap("continue"), desc = "Start" },
		{ "<leader>dt", dap("toggle_breakpoint"), desc = "Toggle Breakpoint" },
		{ "<leader>dx", dap("terminate"), desc = "Terminate" },
		{ "<leader>du", dap("step_out"), desc = "Step Out" },
		{
			"<leader>dM",
			function()
				require("dap-python").test_method()
			end,
			desc = "Test method",
		},
		{ "<leader>e", dapui("eval"), mode = "v", desc = "Evaluate selection" },
	},
	config = function()
		vim.fn.sign_define("DapBreakpoint", { text = "🟥", texthl = "DiagnosticSignError" })
		vim.fn.sign_define("DapBreakpointRejected", { text = "", texthl = "DiagnosticSignHint" })
		vim.fn.sign_define("DapStopped", {
			text = "⭐️",
			texthl = "DiagnosticSignInfo",
			linehl = "DiagnosticUnderlineInfo",
			numhl = "DiagnosticSignInfo",
		})

		require("nvim-dap-virtual-text").setup({
			commented = true,
		})

		local dap, dapui = require("dap"), require("dapui")
		dapui.setup({})
		dap.listeners.after.event_initialized["dapui_config"] = dapui.open
		dap.listeners.before.event_terminated["dapui_config"] = dapui.close
		dap.listeners.before.event_exited["dapui_config"] = dapui.close

		-- runs debugpy through `uv run --with debugpy`, no dedicated virtualenv needed
		require("dap-python").setup("uv")
		require("dap-python").test_runner = "pytest"

		require("dap-go").setup()
	end,
}
