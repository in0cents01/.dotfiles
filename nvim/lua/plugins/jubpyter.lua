local nvim_venv = vim.fn.expand("~/.venvs/nvim")
vim.g.python3_host_prog = nvim_venv .. "/bin/python"
vim.env.PATH = nvim_venv .. "/bin:" .. vim.env.PATH

local marker = "^# %%%%"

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
		if not out then
			return
		end
		out:write(
			'{"cells": [], "metadata": {"kernelspec": {"display_name": "Python 3", "language": "python", "name": "python3"}}, "nbformat": 4, "nbformat_minor": 5}'
		)
		out:close()
	end,
})

local function set_highlights()
	local hl = vim.api.nvim_set_hl
	hl(0, "JupyterCellLine", { bg = "#252526" })
	hl(0, "JupyterCellMark", { fg = "#4ec9b0", bg = "#252526" })
	hl(0, "JupyterCellHint", { fg = "#858585" })
	hl(0, "JupyterCellBorder", { fg = "#3c3c3c" })
	hl(0, "JupyterBar", { fg = "#d4d4d4", bg = "#252526" })
	hl(0, "MoltenCell", { bg = "#1e1e1e" })
	hl(0, "MoltenVirtualText", { fg = "#9cdcfe" })
	hl(0, "MoltenOutputWin", { fg = "#d4d4d4", bg = "#252526" })
	hl(0, "MoltenOutputBorder", { fg = "#3c3c3c" })
	hl(0, "MoltenOutputBorderSuccess", { fg = "#89d185" })
	hl(0, "MoltenOutputBorderFail", { fg = "#f48771" })
end

local function ready()
	return require("molten.status").initialized() ~= ""
end

local function cells()
	local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
	local marks = {}
	for i, line in ipairs(lines) do
		if line:match(marker) then
			table.insert(marks, i)
		end
	end
	if #marks == 0 then
		return { { mark = 0, first = 1, last = #lines, code = true } }
	end
	local list = {}
	for n, m in ipairs(marks) do
		local last = (marks[n + 1] or #lines + 1) - 1
		while last > m and lines[last]:match("^%s*$") do
			last = last - 1
		end
		table.insert(list, {
			mark = m,
			first = m + 1,
			last = last,
			code = not lines[m]:find("[markdown]", 1, true),
		})
	end
	return list
end

local function current_index(list)
	local row = vim.fn.line(".")
	local index = 1
	for n, c in ipairs(list) do
		if c.mark <= row then
			index = n
		end
	end
	return index
end

local queue = {}
local ran = {}
local ran_ns = vim.api.nvim_create_namespace("jupyter_ran")

local function cell_text(c)
	return table.concat(vim.api.nvim_buf_get_lines(0, c.first - 1, c.last, false), "\n")
end

local function ran_mark(c)
	local row = math.max(c.mark, 1) - 1
	local found = vim.api.nvim_buf_get_extmarks(0, ran_ns, { row, 0 }, { row, -1 }, {})
	return found[1] and found[1][1], row
end

local function remember(c)
	local buf = vim.api.nvim_get_current_buf()
	local id, row = ran_mark(c)
	id = vim.api.nvim_buf_set_extmark(buf, ran_ns, row, 0, { id = id })
	ran[buf] = ran[buf] or {}
	ran[buf][id] = cell_text(c)
end

local function evaluate(list)
	local buf = vim.api.nvim_get_current_buf()
	local function send(items)
		for _, c in ipairs(items) do
			if c.code and c.first <= c.last then
				if pcall(vim.fn.MoltenEvaluateRange, c.first, c.last) then
					remember(c)
				end
			end
		end
	end
	if ready() then
		send(list)
		return
	end
	if queue[buf] then
		vim.list_extend(queue[buf], list)
		return
	end
	queue[buf] = vim.list_extend({}, list)
	vim.api.nvim_create_autocmd("User", {
		pattern = "MoltenKernelReady",
		once = true,
		callback = function()
			vim.schedule(function()
				local items = queue[buf] or {}
				queue[buf] = nil
				if vim.api.nvim_buf_is_valid(buf) then
					vim.api.nvim_buf_call(buf, function()
						send(items)
					end)
				end
			end)
		end,
	})
	vim.cmd("MoltenInit python3")
end

local function save()
	vim.cmd("stopinsert")
	local saved = ran[vim.api.nvim_get_current_buf()] or {}
	local changed = {}
	for _, c in ipairs(cells()) do
		local id = ran_mark(c)
		if id and saved[id] ~= cell_text(c) then
			table.insert(changed, c)
		end
	end
	if #changed > 0 and ready() then
		evaluate(changed)
	end
	vim.cmd("write")
end

local function run_cell()
	local list = cells()
	local c = list[current_index(list)]
	local buf = vim.api.nvim_get_current_buf()
	local id = ran_mark(c)
	if id and ready() and (ran[buf] or {})[id] == cell_text(c) then
		local cursor = vim.api.nvim_win_get_cursor(0)
		vim.api.nvim_win_set_cursor(0, { c.first, 0 })
		pcall(vim.cmd, "MoltenDelete")
		vim.api.nvim_win_set_cursor(0, cursor)
		vim.api.nvim_buf_del_extmark(buf, ran_ns, id)
		ran[buf][id] = nil
		return
	end
	evaluate({ c })
end

local function new_cell()
	local list = cells()
	local c = list[current_index(list)]
	local at = math.max(c.last, c.mark)
	vim.api.nvim_buf_set_lines(0, at, at, false, { "", "# %%", "" })
	vim.api.nvim_win_set_cursor(0, { at + 3, 0 })
	vim.cmd("startinsert")
end

local function run_next()
	local list = cells()
	local n = current_index(list)
	evaluate({ list[n] })
	if list[n + 1] then
		vim.api.nvim_win_set_cursor(0, { list[n + 1].mark, 0 })
		vim.cmd("normal! j")
	else
		new_cell()
	end
end

local function run_all()
	evaluate(cells())
end

_G.JupyterRun = run_cell
_G.JupyterNext = run_next
_G.JupyterAll = run_all
_G.JupyterNew = new_cell
_G.JupyterStop = function()
	vim.cmd("MoltenInterrupt")
end
_G.JupyterRestart = function()
	vim.cmd("MoltenRestart!")
end

local toolbar = table.concat({
	"%#JupyterBar#",
	" %@v:lua.JupyterRun@▶ Run (F6)%X ",
	" %@v:lua.JupyterNext@⏭ Next (F7)%X ",
	" %@v:lua.JupyterAll@⏩ All (F8)%X ",
	" %@v:lua.JupyterNew@+ Code (F9)%X ",
	" %@v:lua.JupyterStop@■ Stop%X ",
	" %@v:lua.JupyterRestart@↻ Restart%X ",
	"%=",
})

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
		lazy = false,
		build = ":UpdateRemotePlugins",
		init = function()
			vim.g.molten_auto_open_output = false
			vim.g.molten_virt_text_output = true
			vim.g.molten_wrap_output = true
			vim.g.molten_output_win_max_height = 40
			vim.g.molten_image_provider = "none"
			vim.g.molten_auto_image_popup = true
			vim.g.molten_output_virt_lines = false
			vim.g.molten_use_border_highlights = true
			vim.g.molten_virt_lines_off_by_1 = false
			vim.g.molten_virt_text_max_lines = 100
			vim.g.molten_output_show_more = true
		end,
		config = function()
			set_highlights()
			vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })

			local ns = vim.api.nvim_create_namespace("jupyter_cells")

			local function attach(buf)
				local map = function(modes, key, fn, desc)
					vim.keymap.set(modes, key, fn, { buffer = buf, desc = desc })
				end
				map({ "n", "i", "v" }, "<C-s>", save, "Save and update output")
				map({ "n", "i" }, "<F6>", run_cell, "Run cell or close output")
				map({ "n", "i" }, "<F7>", run_next, "Run cell and go next")
				map({ "n", "i" }, "<F8>", run_all, "Run all cells")
				map({ "n", "i" }, "<F9>", new_cell, "New cell")
				map("n", "<leader>jo", "<cmd>noautocmd MoltenEnterOutput<cr>", "Open output")
				map("n", "<leader>jd", "<cmd>MoltenDelete<cr>", "Delete output")
				map("n", "]c", function()
					vim.fn.search(marker, "W")
				end, "Next cell")
				map("n", "[c", function()
					vim.fn.search(marker, "bW")
				end, "Previous cell")
			end

			local function decorate(buf)
				if not vim.api.nvim_buf_is_valid(buf) or buf ~= vim.api.nvim_get_current_buf() then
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
							virt_text = { { "   [" .. n .. "]", "JupyterCellHint" } },
							virt_text_pos = "eol",
						}
						if i > 1 then
							opts.virt_lines = { { { string.rep("─", 90), "JupyterCellBorder" } } }
							opts.virt_lines_above = true
						end
						vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, opts)
					end
				end
				local is_notebook = vim.api.nvim_buf_get_name(buf):match("%.ipynb$") ~= nil
				if n == 0 and not is_notebook then
					return
				end
				if not vim.b[buf].jupyter_maps then
					vim.b[buf].jupyter_maps = true
					attach(buf)
				end
				vim.schedule(function()
					if vim.api.nvim_get_current_buf() == buf then
						vim.wo.winbar = toolbar
					end
				end)
			end

			vim.api.nvim_create_autocmd({ "BufWinEnter", "BufEnter", "TextChanged", "TextChangedI", "InsertLeave" }, {
				pattern = { "*.py", "*.ipynb" },
				callback = function(a)
					decorate(a.buf)
				end,
			})
			decorate(vim.api.nvim_get_current_buf())

			vim.api.nvim_create_autocmd("User", {
				pattern = "MoltenKernelReady",
				callback = function()
					if vim.api.nvim_buf_get_name(0):match("%.ipynb$") then
						pcall(vim.cmd, "MoltenImportOutput")
					end
				end,
			})
			vim.api.nvim_create_autocmd("BufWritePost", {
				pattern = "*.ipynb",
				callback = function()
					if ready() then
						pcall(vim.cmd, "MoltenExportOutput!")
					end
				end,
			})
		end,
	},
}
