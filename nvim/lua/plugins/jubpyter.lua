-- ~/.config/nvim/lua/plugins/jupyter.lua
-- Jupyter support: jupytext opens .ipynb as `# %%` cells, molten runs them in a real kernel.

-- This venv has pynvim + jupyter_client + ipykernel + jupytext.
local nvim_venv = vim.fn.expand("~/.venvs/nvim")
vim.g.python3_host_prog = nvim_venv .. "/bin/python"
vim.env.PATH = nvim_venv .. "/bin:" .. vim.env.PATH

local marker = "^# %%%%"

-- jupytext throws on 0-byte / whitespace-only .ipynb files; give them a minimal valid notebook first.
vim.api.nvim_create_autocmd("BufReadCmd", {
	pattern = "*.ipynb",
	callback = function(ev)
		local path = vim.fn.resolve(vim.fn.expand(ev.match))
		local f = io.open(path, "r")
		if not f then
			return
		end
		local content = f:read("*a")
		f:close()
		if content and content:match("%S") then
			return
		end
		local out = io.open(path, "w")
		out:write(
			'{"cells": [], "metadata": {"kernelspec": {"display_name": "Python 3", "language": "python", "name": "python3"}}, "nbformat": 4, "nbformat_minor": 5}'
		)
		out:close()
	end,
})

local function set_highlights()
	local hl = vim.api.nvim_set_hl
	hl(0, "JupyterCellLine", { bg = "#141b20" })
	hl(0, "JupyterCellMark", { fg = "#f0b27a", bg = "#141b20" })
	hl(0, "JupyterCellHint", { fg = "#5f6b73" })
	hl(0, "JupyterCellBorder", { fg = "#4a5760" })
	hl(0, "MoltenCell", { bg = "#141b20" })
	hl(0, "MoltenVirtualText", { fg = "#8fa0ab" })
	hl(0, "MoltenOutputWin", { fg = "#dde3e6", bg = "#141b20" })
	hl(0, "MoltenOutputWinNC", { fg = "#dde3e6", bg = "#141b20" })
	hl(0, "MoltenOutputBorder", { fg = "#4a5760" })
	hl(0, "MoltenOutputBorderSuccess", { fg = "#a8d8a0" })
	hl(0, "MoltenOutputBorderFail", { fg = "#f0b27a" })
	hl(0, "MoltenOutputFooter", { fg = "#5f6b73" })
end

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
			set_highlights()
			vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })

			local ns = vim.api.nvim_create_namespace("jupyter_cells")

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

			local function run_range(s, e)
				if s > e then
					return
				end
				local buf = vim.api.nvim_get_current_buf()
				if require("molten.status").initialized() == "" then
					if vim.b[buf].jupyter_init_pending then
						return
					end
					vim.b[buf].jupyter_init_pending = true
					vim.api.nvim_create_autocmd("User", {
						pattern = "MoltenKernelReady",
						once = true,
						callback = function()
							vim.b[buf].jupyter_init_pending = nil
							vim.schedule(function()
								if vim.api.nvim_buf_is_valid(buf) then
									vim.api.nvim_buf_call(buf, function()
										if require("molten.status").initialized() ~= "" then
											pcall(vim.fn.MoltenEvaluateRange, s, e)
										end
									end)
								end
							end)
						end,
					})
					vim.cmd("MoltenInit python3")
					return
				end
				pcall(vim.fn.MoltenEvaluateRange, s, e)
			end

			local function run_cell()
				local s, e = cell_range()
				if s <= e then
					run_range(s, e)
				end
			end

			local function attach_buffer_maps(buf)
				if vim.b[buf].jupyter_maps then
					return
				end
				local name = vim.api.nvim_buf_get_name(buf)
				local is_ipynb = name:match("%.ipynb$") ~= nil
				local lines = vim.api.nvim_buf_get_lines(buf, 0, math.min(200, vim.api.nvim_buf_line_count(buf)), false)
				local has_marker = vim.tbl_contains(
					vim.tbl_map(function(l)
						return l:match(marker) ~= nil
					end, lines),
					true
				)
				if not is_ipynb and not has_marker then
					return
				end
				vim.b[buf].jupyter_maps = true
				vim.keymap.set({ "n", "i" }, "<F6>", run_cell, { buffer = buf, desc = "Run Jupyter cell" })
				vim.keymap.set("n", "]c", function()
					vim.fn.search(marker, "W")
				end, { buffer = buf, desc = "Next cell" })
				vim.keymap.set("n", "[c", function()
					vim.fn.search(marker, "bW")
				end, { buffer = buf, desc = "Prev cell" })
			end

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
							virt_text = { { "   ▶ Run Cell   [" .. n .. "]", "JupyterCellHint" } },
							virt_text_pos = "eol",
						}
						if i > 1 then
							opts.virt_lines = { { { string.rep("─", 90), "JupyterCellBorder" } } }
							opts.virt_lines_above = true
						end
						vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, opts)
					end
				end
				attach_buffer_maps(buf)
			end

			vim.api.nvim_create_autocmd({ "BufEnter", "TextChanged", "TextChangedI", "InsertLeave" }, {
				pattern = { "*.py", "*.ipynb" },
				callback = function(a)
					decorate(a.buf)
				end,
			})
			decorate(vim.api.nvim_get_current_buf())

			local map = vim.keymap.set
			map("n", "<leader>ji", "<cmd>MoltenInit python3<cr>", { desc = "Jupyter: init kernel" })
			map("n", "<leader>jc", run_cell, { desc = "Jupyter: run cell" })
			map("n", "<leader>jl", "<cmd>MoltenEvaluateLine<cr>", { desc = "Jupyter: run line" })
			map("v", "<leader>jv", ":<C-u>MoltenEvaluateVisual<cr>gv", { desc = "Jupyter: run visual" })
			map("n", "<leader>jo", function()
				vim.cmd("noautocmd MoltenEnterOutput")
			end, { desc = "Jupyter: enter output" })
			map("n", "<leader>jh", "<cmd>MoltenHideOutput<cr>", { desc = "Jupyter: hide output" })
			map("n", "<leader>jd", "<cmd>MoltenDelete<cr>", { desc = "Jupyter: delete output" })
			map("n", "<leader>jk", "<cmd>MoltenRestart!<cr>", { desc = "Jupyter: restart kernel" })
			map("n", "<leader>jx", "<cmd>MoltenInterrupt<cr>", { desc = "Jupyter: interrupt kernel" })
			map("n", "<leader>jn", "o# %%<cr>", { desc = "Jupyter: new cell" })
		end,
	},
}
