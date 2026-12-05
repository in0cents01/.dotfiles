-- ~/.config/nvim/lua/plugins/look.lua
-- VS Code Light+ look, no italics, lualine (statusline bottom, tabline top).
-- Needs a Nerd Font in your terminal for the icons.
-- Works on Neovim 0.9+.
-- (needs { import = "plugins" } in your lazy.setup list in init.lua)

---------------------------------------------------------------------------
-- Options
---------------------------------------------------------------------------
vim.opt.termguicolors = true
vim.o.background = "light"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.showmode = false
vim.opt.laststatus = 3
vim.opt.showtabline = 2
vim.opt.signcolumn = "yes"
vim.opt.fillchars = { eob = " ", vert = "│" }

-- Hide invisible characters
vim.opt.list = false
vim.opt.listchars = { eol = " ", tab = "  ", trail = " " }

-- LazyVim re-enables `list` later, so force it off again after startup
vim.api.nvim_create_autocmd({ "VimEnter", "BufWinEnter", "FileType" }, {
	callback = function()
		vim.opt_local.list = false
	end,
})

vim.diagnostic.config({
	virtual_text = false,
	severity_sort = true,
	underline = true,
})

---------------------------------------------------------------------------
-- Nerd Font glyphs (written as code points so they can't get lost)
---------------------------------------------------------------------------
local function g(code)
	return vim.fn.nr2char(code)
end
local edge_l, edge_r = "", ""
local branch_icon, lock_icon = g(0xe0a0), g(0xf023)
local ico = {
	error = g(0xf057) .. " ",
	warn = g(0xf071) .. " ",
	info = g(0xf05a) .. " ",
	hint = g(0xf0eb) .. " ",
}

---------------------------------------------------------------------------
-- VS Code Light+ palette (edit these to taste)
---------------------------------------------------------------------------
local c = {
	-- UI
	bg = "#ffffff",
	bg_alt = "#f3f3f3",
	bg_line = "#f5f5f5",
	bg_sel = "#add6ff",
	bg_raised = "#e1e1e1",
	border = "#e5e5e5",
	dim = "#8a8a8a",
	line_nr = "#6e7681",
	fg = "#3b3b3b",
	fg_hi = "#000000",

	-- statusline accents
	normal = "#007acc",
	insert = "#16825d",
	visual = "#af00db",
	replace = "#c72e0f",
	command = "#007acc",

	-- syntax (Light+)
	comment = "#008000",
	keyword = "#0000ff",
	control = "#af00db",
	func = "#795e26",
	string = "#a31515",
	number = "#098658",
	type = "#267f99",
	const = "#0070c1",
	var = "#001080",
	preproc = "#0000ff",
	operator = "#3b3b3b",
	special = "#ee0000",
}

---------------------------------------------------------------------------
-- Highlights
---------------------------------------------------------------------------
local allowed = {
	"fg",
	"bg",
	"sp",
	"bold",
	"underline",
	"undercurl",
	"underdouble",
	"underdotted",
	"underdashed",
	"strikethrough",
	"reverse",
	"standout",
	"nocombine",
	"blend",
}

local function strip_italic()
	local ok, all = pcall(vim.api.nvim_get_hl, 0, {})
	if not ok or type(all) ~= "table" then
		return
	end
	for name in pairs(all) do
		local ok2, h = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
		if ok2 and type(h) == "table" and (h.italic or h.cursive) then
			local new = {}
			for _, key in ipairs(allowed) do
				if h[key] ~= nil then
					new[key] = h[key]
				end
			end
			pcall(vim.api.nvim_set_hl, 0, name, new)
		end
	end
end

-- Runs after ANY colorscheme loads, so nothing can override the look
local applying = false
local function apply_look()
	if applying then
		return
	end
	applying = true

	local function hl(name, val)
		pcall(vim.api.nvim_set_hl, 0, name, val)
	end

	-- Base
	hl("Normal", { fg = c.fg, bg = c.bg })
	hl("NormalNC", { fg = c.fg, bg = c.bg })
	hl("NormalFloat", { fg = c.fg, bg = c.bg_alt })
	hl("FloatBorder", { fg = c.border, bg = c.bg_alt })
	hl("FloatTitle", { fg = c.fg_hi, bg = c.bg_alt, bold = true })
	hl("SignColumn", { bg = c.bg })
	hl("FoldColumn", { fg = c.dim, bg = c.bg })
	hl("Folded", { fg = c.dim, bg = c.bg_alt })
	hl("EndOfBuffer", { fg = c.bg, bg = c.bg })
	hl("ColorColumn", { bg = c.bg_line })
	hl("WinSeparator", { fg = c.border, bg = c.bg })
	hl("VertSplit", { fg = c.border, bg = c.bg })

	-- Lines
	hl("LineNr", { fg = c.line_nr, bg = c.bg })
	hl("CursorLine", { bg = c.bg_line })
	hl("CursorLineNr", { fg = "#0b216f", bg = c.bg_line, bold = true })
	hl("CursorLineSign", { bg = c.bg_line })

	-- Invisible chars
	hl("NonText", { fg = c.dim })
	hl("Whitespace", { fg = c.dim })

	-- Syntax
	hl("Comment", { fg = c.comment })
	hl("Constant", { fg = c.const })
	hl("String", { fg = c.string })
	hl("Character", { fg = c.string })
	hl("Number", { fg = c.number })
	hl("Boolean", { fg = c.keyword })
	hl("Float", { fg = c.number })
	hl("Identifier", { fg = c.var })
	hl("Function", { fg = c.func })
	hl("Statement", { fg = c.control })
	hl("Conditional", { fg = c.control })
	hl("Repeat", { fg = c.control })
	hl("Label", { fg = c.control })
	hl("Keyword", { fg = c.keyword })
	hl("Exception", { fg = c.control })
	hl("Operator", { fg = c.operator })
	hl("PreProc", { fg = c.preproc })
	hl("Include", { fg = c.control })
	hl("Define", { fg = c.preproc })
	hl("Macro", { fg = c.preproc })
	hl("Type", { fg = c.type })
	hl("StorageClass", { fg = c.keyword })
	hl("Structure", { fg = c.type })
	hl("Typedef", { fg = c.type })
	hl("Special", { fg = c.special })
	hl("SpecialChar", { fg = c.special })
	hl("Delimiter", { fg = c.operator })
	hl("Title", { fg = c.fg_hi, bold = true })
	hl("Todo", { fg = c.fg_hi, bg = c.bg_sel, bold = true })

	-- Treesitter extras
	hl("@variable", { fg = c.var })
	hl("@variable.parameter", { fg = c.var })
	hl("@variable.builtin", { fg = c.keyword })
	hl("@property", { fg = c.var })
	hl("@field", { fg = c.var })
	hl("@constant", { fg = c.const })
	hl("@constant.builtin", { fg = c.keyword })
	hl("@function", { fg = c.func })
	hl("@function.call", { fg = c.func })
	hl("@function.builtin", { fg = c.func })
	hl("@type", { fg = c.type })
	hl("@keyword", { fg = c.keyword })
	hl("@keyword.return", { fg = c.control })
	hl("@keyword.conditional", { fg = c.control })
	hl("@keyword.repeat", { fg = c.control })
	hl("@punctuation", { fg = c.operator })
	hl("@punctuation.bracket", { fg = c.operator })
	hl("@punctuation.delimiter", { fg = c.operator })
	hl("@comment", { fg = c.comment })

	-- Selection and search
	hl("Visual", { bg = c.bg_sel })
	hl("Search", { fg = c.fg_hi, bg = "#f8c9ab" })
	hl("IncSearch", { fg = c.fg_hi, bg = "#f2a96b" })
	hl("MatchParen", { fg = c.fg_hi, bg = "#c9e0f7", bold = true })

	-- Menus
	hl("Pmenu", { fg = c.fg, bg = c.bg_alt })
	hl("PmenuSel", { fg = c.fg_hi, bg = c.bg_sel, bold = true })
	hl("PmenuSbar", { bg = c.bg_alt })
	hl("PmenuThumb", { bg = "#c1c1c1" })

	-- Bars
	hl("StatusLine", { fg = c.fg, bg = c.bg_alt })
	hl("StatusLineNC", { fg = c.dim, bg = c.bg_alt })
	hl("TabLine", { fg = c.dim, bg = c.bg_alt })
	hl("TabLineFill", { bg = c.bg_alt })
	hl("TabLineSel", { fg = c.fg_hi, bg = c.bg })
	hl("WinBar", { fg = c.fg, bg = c.bg })
	hl("WinBarNC", { fg = c.dim, bg = c.bg })

	-- Diagnostics
	hl("DiagnosticError", { fg = "#e51400" })
	hl("DiagnosticWarn", { fg = "#bf8803" })
	hl("DiagnosticInfo", { fg = "#1a85ff" })
	hl("DiagnosticHint", { fg = c.dim })

	-- File explorer
	hl("NeoTreeNormal", { fg = c.fg, bg = c.bg_alt })
	hl("NeoTreeNormalNC", { fg = c.fg, bg = c.bg_alt })
	hl("NeoTreeEndOfBuffer", { fg = c.bg_alt, bg = c.bg_alt })
	hl("NeoTreeWinSeparator", { fg = c.border, bg = c.bg })
	hl("NeoTreeDirectoryName", { fg = c.fg })
	hl("NeoTreeRootName", { fg = c.fg_hi, bold = true })

	-- Completion menu (blink.cmp)
	hl("BlinkCmpMenu", { bg = c.bg_alt })
	hl("BlinkCmpMenuBorder", { fg = c.border, bg = c.bg_alt })
	hl("BlinkCmpMenuSelection", { bg = c.bg_sel, bold = true })
	hl("BlinkCmpDoc", { bg = c.bg_alt })
	hl("BlinkCmpDocBorder", { fg = c.border, bg = c.bg_alt })

	-- No italics anywhere
	pcall(strip_italic)

	applying = false
end

vim.api.nvim_create_autocmd("ColorScheme", { callback = apply_look })
vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", callback = apply_look })

---------------------------------------------------------------------------
-- Lualine theme (a = mode, b = raised box, c = flat bar)
---------------------------------------------------------------------------
local function mode(accent)
	return {
		a = { fg = "#ffffff", bg = accent, gui = "bold" },
		b = { fg = c.fg, bg = c.bg_raised },
		c = { fg = c.fg, bg = c.bg_alt },
	}
end

local light_theme = {
	normal = mode(c.normal),
	insert = mode(c.insert),
	visual = mode(c.visual),
	replace = mode(c.replace),
	command = mode(c.command),
	inactive = {
		a = { fg = c.dim, bg = c.bg_alt },
		b = { fg = c.dim, bg = c.bg_alt },
		c = { fg = c.dim, bg = c.bg_alt },
	},
}

---------------------------------------------------------------------------
-- Plugins
---------------------------------------------------------------------------
return {
	-- Disable plugins that add visual noise
	{ "lewis6991/gitsigns.nvim", enabled = false },
	{ "lukas-reineke/indent-blankline.nvim", enabled = false },
	{ "akinsho/bufferline.nvim", enabled = false }, -- lualine draws the top bar instead

	-- Disable indent guides from snacks.nvim
	{
		"folke/snacks.nvim",
		optional = true,
		opts = {
			indent = { enabled = false },
			scope = { enabled = false },
		},
	},

	-- Disable themes that would clash
	{ "catppuccin/nvim", enabled = false },
	{ "ellisonleao/gruvbox.nvim", enabled = false },
	{ "folke/tokyonight.nvim", enabled = false },

	-- Base colorscheme (the ColorScheme autocmd above then applies Light+)
	{
		"LazyVim/LazyVim",
		optional = true,
		opts = {
			colorscheme = "default",
		},
	},

	-- Statusline (bottom) + tabline (top)
	{
		"nvim-lualine/lualine.nvim",
		opts = function(_, opts)
			opts.options = {
				theme = light_theme,
				globalstatus = true,
				icons_enabled = true,
				component_separators = { left = "", right = "" },
				section_separators = { left = "", right = "" },
				disabled_filetypes = { statusline = { "dashboard", "alpha", "starter" } },
			}

			-- Bottom bar: [mode][branch] file ... diagnostics filetype [progress][location]
			opts.sections = {
				lualine_a = {
					{ "mode", separator = { left = edge_l, right = edge_r }, padding = { left = 1, right = 1 } },
				},
				lualine_b = {
					{ "branch", icon = branch_icon, padding = { left = 1, right = 1 } },
				},
				lualine_c = {
					{
						"filename",
						path = 0,
						symbols = { modified = " ●", readonly = " " .. lock_icon, unnamed = "[No Name]" },
					},
				},
				lualine_x = {
					{
						"diagnostics",
						symbols = { error = ico.error, warn = ico.warn, info = ico.info, hint = ico.hint },
					},
					{ "filetype", icon_only = false, colored = false },
				},
				lualine_y = { { "progress", padding = { left = 1, right = 1 } } },
				lualine_z = {
					{ "location", separator = { left = edge_l, right = edge_r }, padding = { left = 1, right = 1 } },
				},
			}
			opts.inactive_sections = {
				lualine_c = { "filename" },
				lualine_x = { "location" },
			}

			-- Top bar
			opts.tabline = {
				lualine_a = {
					{
						"buffers",
						mode = 0,
						show_filename_only = true,
						show_modified_status = true,
						symbols = { modified = " ●", alternate_file = "", directory = "" },
						separator = { left = edge_l, right = edge_r },
						buffers_color = {
							active = { fg = "#ffffff", bg = c.normal, gui = "bold" },
							inactive = { fg = c.dim, bg = c.bg_alt },
						},
					},
				},
				lualine_z = {
					{ "tabs", mode = 0, separator = { left = edge_l, right = edge_r } },
				},
			}

			opts.extensions = { "lazy", "neo-tree", "quickfix" }
			return opts
		end,
	},
}
