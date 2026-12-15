vim.g.python3_host_prog = vim.fn.expand("~/.venvs/nvim/bin/python")
vim.env.PATH = vim.fn.expand("~/.venvs/nvim/bin") .. ":" .. vim.env.PATH

return {
	{
		"GCBallesteros/jupytext.nvim",
		lazy = false,
		opts = {
			style = "percent",
			output_extension = "py",
			force_ft = "python",
		},
	},

	{
		"benlubas/molten-nvim",
		version = "^1.0.0",
		build = ":UpdateRemotePlugins",
		init = function()
			vim.g.molten_auto_open_output = false
			vim.g.molten_virt_text_output = true
			vim.g.molten_wrap_output = true
			vim.g.molten_output_win_max_height = 20
			vim.g.molten_image_provider = "none"
			vim.g.molten_output_virt_lines = true
			vim.g.molten_use_border_highlights = true
			vim.g.molten_virt_lines_off_by_1 = true
			vim.g.molten_virt_text_max_lines = 30
			vim.g.molten_output_show_more = true
			vim.g.molten_cover_empty_lines = false
			vim.g.molten_output_win_border = { "", "─", "", "" }
		end,
		config = function()
			local marker = "^# %%%%"

			local function set_highlights()
				local hl = vim.api.nvim_set_hl
				hl(0, "JupyterCellLine", { bg = "#252526" })
				hl(0, "JupyterCellMark", { fg = "#569cd6", bg = "#252526", bold = true })
				hl(0, "JupyterCellHint", { fg = "#6a9955", bg = "#252526" })
				hl(0, "JupyterCellBorder", { fg = "#3c3c3c" })
				hl(0, "MoltenCell", { bg = "#1f1f1f" })
				hl(0, "MoltenVirtualText", { fg = "#cccccc" })
				hl(0, "MoltenOutputWin", { fg = "#cccccc", bg = "#1e1e1e" })
				hl(0, "MoltenOutputWinNC", { fg = "#cccccc", bg = "#1e1e1e" })
				hl(0, "MoltenOutputBorder", { fg = "#3c3c3c" })
				hl(0, "MoltenOutputBorderSuccess", { fg = "#89d185" })
				hl(0, "MoltenOutputBorderFail", { fg = "#f48771" })
				hl(0, "MoltenOutputFooter", { fg = "#858585" })
			end
			set_highlights()
			vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })

			local ns = vim.api.nvim_create_namespace("jupyter_cells")

			local function decorate(buf)
				if not vim.api.nvim_buf_is_valid(buf) then
					return
				end
				vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
				local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
				local n = 0
				for i, line in ipairs(lines) do
					if line:match(marker) then
						n = n + 1
						local opts = {
							line_hl_group = "JupyterCellLine",
							end_col = #line,
							hl_group = "JupyterCellMark",
							virt_text = { { "   ▶ Run Cell   ⏬ Run Below   [" .. n .. "]", "JupyterCellHint" } },
							virt_text_pos = "eol",
						}
						if i > 1 then
							opts.virt_lines = { { { string.rep("─", 90), "JupyterCellBorder" } } }
							opts.virt_lines_above = true
						end
						vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, opts)
					end
				end
			end

			vim.api.nvim_create_autocmd({ "BufEnter", "TextChanged", "TextChangedI", "InsertLeave" }, {
				pattern = { "*.py", "*.ipynb" },
				callback = function(a)
					decorate(a.buf)
				end,
			})
			decorate(vim.api.nvim_get_current_buf())

			local function cell_range()
				local cur, last = vim.fn.line("."), vim.fn.line("$")
				local s, e, has = 1, last, false
				for l = cur, 1, -1 do
					if vim.fn.getline(l):match(marker) then
						s = l + 1
						has = true
						break
					end
				end
				for l = cur + 1, last do
					if vim.fn.getline(l):match(marker) then
						e = l - 1
						has = true
						break
					end
				end
				return s, e, has
			end

			local function run_cell()
				if require("molten.status").initialized() == "" then
					vim.cmd("MoltenInit python3")
					vim.defer_fn(run_cell, 800)
					return
				end
				local s, e, has = cell_range()
				if s > e then
					return
				end
				vim.fn.setpos("'<", { 0, s, 1, 0 })
				vim.fn.setpos("'>", { 0, e, 1, 0 })
				vim.cmd("MoltenEvaluateVisual")
				if has then
					vim.api.nvim_win_set_cursor(0, { math.min(e + 2, vim.fn.line("$")), 0 })
				end
			end

			local map = vim.keymap.set
			map({ "n", "i" }, "<F6>", run_cell, { desc = "Run Jupyter cell" })
			map("n", "<leader>mi", "<cmd>MoltenInit python3<cr>", { desc = "Init kernel" })
			map("n", "<leader>ml", "<cmd>MoltenEvaluateLine<cr>", { desc = "Run line" })
			map("v", "<leader>mr", ":<C-u>MoltenEvaluateVisual<cr>gv", { desc = "Run selection" })
			map("n", "<leader>mo", "<cmd>MoltenEnterOutput<cr>", { desc = "Open output" })
			map("n", "<leader>mh", "<cmd>MoltenHideOutput<cr>", { desc = "Hide output" })
			map("n", "<leader>md", "<cmd>MoltenDelete<cr>", { desc = "Delete output" })
			map("n", "<leader>mk", "<cmd>MoltenRestart!<cr>", { desc = "Restart kernel" })
			map("n", "]c", function()
				vim.fn.search(marker, "W")
			end, { desc = "Next cell" })
			map("n", "[c", function()
				vim.fn.search(marker, "bW")
			end, { desc = "Prev cell" })
			map("n", "<leader>mn", "o# %%<cr>", { desc = "New cell" })
		end,
	},
}
