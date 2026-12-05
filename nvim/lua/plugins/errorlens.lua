-- ~/.config/nvim/lua/plugins/errorlens.lua

----------------------------------------------------------------------
-- Colors (picked to read well on a light background)
----------------------------------------------------------------------
local function colors()
	local set = vim.api.nvim_set_hl
	local c = {
		Error = "#e51400", -- red
		Warn = "#bf8803", -- yellow
		Info = "#1a85ff", -- blue
		Hint = "#008000", -- green
	}
	for name, fg in pairs(c) do
		set(0, "Diagnostic" .. name, { fg = fg })
		set(0, "DiagnosticSign" .. name, { fg = fg })
		set(0, "DiagnosticVirtualText" .. name, { fg = fg })
		set(0, "DiagnosticUnderline" .. name, { undercurl = true, sp = fg })
	end
end

----------------------------------------------------------------------
-- Keep each message on ONE line (cut with … if too long)
----------------------------------------------------------------------
local function fit(d)
	local msg = d.message:gsub("\n.*", "")
	local info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
	local line = vim.api.nvim_buf_get_lines(d.bufnr, d.lnum, d.lnum + 1, false)[1] or ""
	local room = info.width - info.textoff - vim.fn.strdisplaywidth(line) - 6
	if room < 12 then
		room = 12
	end
	if vim.fn.strdisplaywidth(msg) > room then
		msg = vim.fn.strcharpart(msg, 0, room - 1) .. "…"
	end
	return msg
end

----------------------------------------------------------------------
-- Apply the error lens look
----------------------------------------------------------------------
local function apply()
	vim.diagnostic.config({
		virtual_text = { prefix = "■", spacing = 2, source = false, format = fit },
		severity_sort = true,
		update_in_insert = false,
		underline = true,
		signs = {
			text = {
				[vim.diagnostic.severity.ERROR] = "■",
				[vim.diagnostic.severity.WARN] = "■",
				[vim.diagnostic.severity.INFO] = "■",
				[vim.diagnostic.severity.HINT] = "■",
			},
		},
		float = { border = "rounded", source = true, header = "", prefix = "" },
	})
	colors()
end

apply()
vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", callback = apply })
vim.api.nvim_create_autocmd("LspAttach", { callback = apply })
vim.api.nvim_create_autocmd("ColorScheme", { callback = colors })

vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show error" })

----------------------------------------------------------------------
-- Error list panel
----------------------------------------------------------------------
return {
	{
		"folke/trouble.nvim",
		cmd = "Trouble",
		keys = {
			{ "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "All diagnostics" },
			{ "<leader>xb", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics" },
		},
		opts = {},
	},
}
