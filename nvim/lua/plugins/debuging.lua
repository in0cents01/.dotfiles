-- ~/.config/nvim/lua/plugins/dap.lua
return {
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			"rcarriga/nvim-dap-ui",
			"nvim-neotest/nvim-nio",
			"theHamsta/nvim-dap-virtual-text",
			"mfussenegger/nvim-dap-python",
			"mason-org/mason.nvim",
			"jay-babu/mason-nvim-dap.nvim",
		},
		keys = {
			-- VS Code style F-keys
			{
				"<F8>",
				function()
					require("dap").continue()
				end,
				desc = "Debug: Start/Continue",
			},
			{
				"<F5>",
				function()
					require("dap").continue()
				end,
				desc = "Debug: Start/Continue",
			},
			{
				"<F9>",
				function()
					require("dap").toggle_breakpoint()
				end,
				desc = "Debug: Toggle breakpoint",
			},
			{
				"<F10>",
				function()
					require("dap").step_over()
				end,
				desc = "Debug: Step over",
			},
			{
				"<F7>",
				function()
					require("dap").step_into()
				end,
				desc = "Debug: Step into",
			},
			{
				"<F12>",
				function()
					require("dap").step_out()
				end,
				desc = "Debug: Step out",
			},
			{
				"<S-F5>",
				function()
					require("dap").terminate()
				end,
				desc = "Debug: Stop",
			},

			-- Leader keys
			{
				"<leader>db",
				function()
					require("dap").toggle_breakpoint()
				end,
				desc = "Toggle breakpoint",
			},
			{
				"<leader>dB",
				function()
					require("dap").set_breakpoint(vim.fn.input("Condition: "))
				end,
				desc = "Conditional breakpoint",
			},
			{
				"<leader>dL",
				function()
					require("dap").set_breakpoint(nil, nil, vim.fn.input("Log message: "))
				end,
				desc = "Logpoint",
			},
			{
				"<leader>dc",
				function()
					require("dap").continue()
				end,
				desc = "Continue",
			},
			{
				"<leader>dC",
				function()
					require("dap").run_to_cursor()
				end,
				desc = "Run to cursor",
			},
			{
				"<leader>dr",
				function()
					require("dap").repl.toggle()
				end,
				desc = "Debug console",
			},
			{
				"<leader>dl",
				function()
					require("dap").run_last()
				end,
				desc = "Run last",
			},
			{
				"<leader>dR",
				function()
					require("dap").restart()
				end,
				desc = "Restart",
			},
			{
				"<leader>dx",
				function()
					require("dap").terminate()
				end,
				desc = "Stop",
			},
			{
				"<leader>dX",
				function()
					require("dap").clear_breakpoints()
				end,
				desc = "Clear all breakpoints",
			},
			{
				"<leader>du",
				function()
					require("dapui").toggle()
				end,
				desc = "Toggle debug panel",
			},
			{
				"<leader>de",
				function()
					require("dapui").eval()
				end,
				mode = { "n", "v" },
				desc = "Evaluate",
			},
			{
				"<leader>dw",
				function()
					require("dapui").elements.watches.add(vim.fn.expand("<cword>"))
				end,
				desc = "Add to watch",
			},
		},
		config = function()
			local dap = require("dap")
			local dapui = require("dapui")

			---------------------------------------------------------------
			-- Debug adapters (installed with Mason)
			---------------------------------------------------------------
			require("mason-nvim-dap").setup({
				automatic_installation = true,
				ensure_installed = {
					"debugpy", -- Python
					"codelldb", -- C, C++, Rust
					"delve", -- Go
					"js-debug-adapter", -- JavaScript, TypeScript, Node
					"bash-debug-adapter", -- Bash
					"java-debug-adapter", -- Java
					"netcoredbg", -- C#
					"php-debug-adapter", -- PHP
				},
				handlers = {}, -- default setup for every installed adapter
			})

			-- Python (uses the debugpy installed by Mason)
			local debugpy = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
			require("dap-python").setup(debugpy)

			-- C, C++, Rust: asks for the executable path
			dap.configurations.c = {
				{
					name = "Launch file",
					type = "codelldb",
					request = "launch",
					program = function()
						return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/", "file")
					end,
					cwd = "${workspaceFolder}",
					stopOnEntry = false,
				},
			}
			dap.configurations.cpp = dap.configurations.c
			dap.configurations.rust = dap.configurations.c

			---------------------------------------------------------------
			-- Debug panel: VS Code layout
			---------------------------------------------------------------
			dapui.setup({
				icons = { expanded = "▾", collapsed = "▸", current_frame = "▸" },
				mappings = {
					expand = { "<CR>", "<2-LeftMouse>" },
					open = "o",
					remove = "d",
					edit = "e",
					repl = "r",
					toggle = "t",
				},
				layouts = {
					{
						-- Left sidebar: VARIABLES / WATCH / CALL STACK / BREAKPOINTS
						position = "left",
						size = 42,
						elements = {
							{ id = "scopes", size = 0.35 }, -- Variables
							{ id = "watches", size = 0.20 }, -- Watch
							{ id = "stacks", size = 0.25 }, -- Call stack
							{ id = "breakpoints", size = 0.20 }, -- Breakpoints
						},
					},
					{
						-- Bottom: DEBUG CONSOLE
						position = "bottom",
						size = 12,
						elements = {
							{ id = "repl", size = 0.5 },
							{ id = "console", size = 0.5 },
						},
					},
				},
				-- Toolbar buttons on the console window, like VS Code
				controls = {
					enabled = true,
					element = "repl",
					icons = {
						pause = "",
						play = "",
						step_into = "",
						step_over = "",
						step_out = "",
						step_back = "",
						run_last = "",
						terminate = "",
						disconnect = "",
					},
				},
				floating = {
					border = "rounded",
					mappings = { close = { "q", "<Esc>" } },
				},
				render = { indent = 1 },
			})

			-- Inline variable values next to the code
			require("nvim-dap-virtual-text").setup({
				commented = true,
				virt_text_pos = "eol",
			})

			-- Open and close the panel automatically
			dap.listeners.after.event_initialized["dapui"] = function()
				dapui.open()
			end
			dap.listeners.before.event_terminated["dapui"] = function()
				dapui.close()
			end
			dap.listeners.before.event_exited["dapui"] = function()
				dapui.close()
			end

			---------------------------------------------------------------
			-- VS Code colors and signs
			---------------------------------------------------------------
			local function set_highlights()
				vim.api.nvim_set_hl(0, "DapBreakpoint", { fg = "#e51400" })
				vim.api.nvim_set_hl(0, "DapBreakpointCondition", { fg = "#e5a000" })
				vim.api.nvim_set_hl(0, "DapLogPoint", { fg = "#61afef" })
				vim.api.nvim_set_hl(0, "DapBreakpointRejected", { fg = "#848484" })
				vim.api.nvim_set_hl(0, "DapStopped", { fg = "#ffcc00" })
				vim.api.nvim_set_hl(0, "DapStoppedLine", { bg = "#3a3d1f" }) -- yellow line
				vim.api.nvim_set_hl(0, "NvimDapVirtualText", { fg = "#808080" })
			end
			set_highlights()
			vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })

			vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DapBreakpoint" })
			vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DapBreakpointCondition" })
			vim.fn.sign_define("DapLogPoint", { text = "◆", texthl = "DapLogPoint" })
			vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DapBreakpointRejected" })
			vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DapStopped", linehl = "DapStoppedLine" })
		end,
	},
}
