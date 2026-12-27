-- ~/.config/nvim/lua/plugins/look.lua
-- flat minimal look: soft blue / orange / purple / green, transparent bg, no bold, no italic
vim.opt.termguicolors = true
vim.o.background = "dark"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = false
vim.opt.showmode = false
vim.opt.laststatus = 3
vim.opt.showtabline = 0 -- no buffer tabs
vim.opt.signcolumn = "no"
vim.opt.list = false
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.fillchars = { eob = "~", vert = "|" }
vim.opt.pumheight = 8
vim.opt.pumblend = 0
vim.opt.winblend = 0
-- no borders on any floating window (nvim 0.11+)
pcall(function()
	vim.o.winborder = "none"
end)

-- set to false if you want a solid background again
local transparent = true

-- palette
local bg_solid = "#0b1013"
local bg = transparent and "NONE" or bg_solid
local fg = "#dde3e6" -- plain text
local dim = "#5f6b73" -- line numbers, end-of-buffer
local comment = "#8fa0ab" -- grey-blue comments

local blue = "#8fc4f5" -- light blue: functions, directories
local orange = "#f0b27a" -- light orange: keywords
local purple = "#c9a9e8" -- light purple: types, numbers
local green = "#a8d8a0" -- light green: strings

local search_bg = "#f5cc9a"
local search_fg = "#0b1013"
local visual_bg = "#26343d"
local float_bg = "#141b20" -- popups stay solid so they are readable
local sel_bg = "#2f3d47"

local function apply_look()
	local set = vim.api.nvim_set_hl

	-- base surfaces
	for _, name in ipairs({
		"Normal",
		"NormalNC",
		"SignColumn",
		"StatusLine",
		"StatusLineNC",
		"MsgArea",
		"NeoTreeNormal",
		"NeoTreeNormalNC",
	}) do
		set(0, name, { fg = fg, bg = bg })
	end
	set(0, "LineNr", { fg = dim, bg = bg })
	set(0, "CursorLineNr", { fg = fg, bg = bg })
	set(0, "EndOfBuffer", { fg = dim, bg = bg })
	set(0, "WinSeparator", { fg = "#4a5760", bg = bg })
	set(0, "Directory", { fg = blue })
	set(0, "Title", { fg = orange })

	-- plain text groups
	for _, name in ipairs({
		"Identifier",
		"Special",
		"Operator",
		"Delimiter",
		"Macro",
	}) do
		set(0, name, { fg = fg })
	end

	-- light blue: functions and constants
	for _, name in ipairs({ "Function", "Constant", "Boolean" }) do
		set(0, name, { fg = blue })
	end

	-- light purple: types and structures
	for _, name in ipairs({ "Type", "Structure", "Typedef", "StorageClass" }) do
		set(0, name, { fg = purple })
	end

	-- light orange: keywords
	for _, name in ipairs({
		"Statement",
		"Keyword",
		"Conditional",
		"Repeat",
		"Label",
		"Exception",
		"PreProc",
		"Include",
		"Define",
		"PreCondit",
	}) do
		set(0, name, { fg = orange })
	end

	set(0, "Comment", { fg = comment })

	-- light green: strings
	set(0, "String", { fg = green })
	set(0, "Character", { fg = green })
	set(0, "SpecialChar", { fg = green })

	-- light purple: numbers
	set(0, "Number", { fg = purple })
	set(0, "Float", { fg = purple })

	-- treesitter
	set(0, "@variable", { fg = fg })
	set(0, "@variable.parameter", { fg = fg })
	set(0, "@property", { fg = fg })
	set(0, "@constant", { fg = blue })
	set(0, "@constant.macro", { fg = fg })
	set(0, "@function", { fg = blue })
	set(0, "@function.call", { fg = blue })
	set(0, "@function.method", { fg = blue })
	set(0, "@type", { fg = purple })
	set(0, "@type.builtin", { fg = purple })
	set(0, "@keyword", { fg = orange })
	set(0, "@punctuation", { fg = fg })
	set(0, "@string", { fg = green })
	set(0, "@string.escape", { fg = blue })
	set(0, "@number", { fg = purple })
	set(0, "@comment", { fg = comment })

	-- search / selection
	set(0, "Search", { fg = search_fg, bg = search_bg })
	set(0, "IncSearch", { fg = search_fg, bg = search_bg })
	set(0, "CurSearch", { fg = search_fg, bg = search_bg })
	set(0, "Visual", { bg = visual_bg })
	set(0, "MatchParen", { fg = orange, underline = true })

	-- floating windows and completion menu
	for _, name in ipairs({ "NormalFloat", "FloatBorder", "FloatTitle", "Pmenu", "PmenuSbar", "PmenuThumb" }) do
		set(0, name, { fg = fg, bg = float_bg })
	end
	set(0, "PmenuSel", { fg = "#ffffff", bg = sel_bg })
	set(0, "PmenuKind", { fg = dim, bg = float_bg })
	set(0, "PmenuExtra", { fg = dim, bg = float_bg })
	set(0, "BlinkCmpMenu", { fg = fg, bg = float_bg })
	set(0, "BlinkCmpMenuBorder", { fg = float_bg, bg = float_bg })
	set(0, "BlinkCmpMenuSelection", { fg = "#ffffff", bg = sel_bg })
	set(0, "BlinkCmpLabel", { fg = fg })
	set(0, "BlinkCmpLabelMatch", { fg = orange })
	set(0, "BlinkCmpLabelDeprecated", { fg = dim, strikethrough = true })
	set(0, "BlinkCmpLabelDetail", { fg = dim })
	set(0, "BlinkCmpDoc", { fg = fg, bg = float_bg })
	set(0, "BlinkCmpDocBorder", { fg = float_bg, bg = float_bg })
	set(0, "BlinkCmpSignatureHelp", { fg = fg, bg = float_bg })
	set(0, "BlinkCmpSignatureHelpBorder", { fg = float_bg, bg = float_bg })
	set(0, "BlinkCmpSignatureHelpActiveParameter", { fg = orange, underline = true })
	set(0, "WhichKeyNormal", { fg = fg, bg = float_bg })

	-- diagnostics: underline only, in the soft colors
	set(0, "DiagnosticError", { fg = orange })
	set(0, "DiagnosticWarn", { fg = orange })
	set(0, "DiagnosticInfo", { fg = blue })
	set(0, "DiagnosticHint", { fg = green })
	set(0, "DiagnosticOk", { fg = green })
	set(0, "DiagnosticUnderlineError", { underline = true, sp = orange })
	set(0, "DiagnosticUnderlineWarn", { underline = true, sp = orange })
	set(0, "DiagnosticUnderlineInfo", { underline = true, sp = blue })
	set(0, "DiagnosticUnderlineHint", { underline = true, sp = green })
	set(0, "DiagnosticUnderlineOk", { underline = true, sp = green })
end

-- no italic and no bold anywhere
local function remove_italic_bold()
	for name, h in pairs(vim.api.nvim_get_hl(0, {})) do
		if not h.link then
			h.italic = false
			h.bold = false
			h.default = nil
			pcall(vim.api.nvim_set_hl, 0, name, h)
		end
	end
end

local function refresh()
	apply_look()
	remove_italic_bold()
end

vim.api.nvim_create_autocmd("ColorScheme", { callback = refresh })
-- again after plugins have added their own colors
vim.api.nvim_create_autocmd("User", {
	pattern = "VeryLazy",
	callback = vim.schedule_wrap(refresh),
})
vim.cmd.colorscheme("default")

local flat = {
	a = { fg = fg, bg = bg },
	b = { fg = fg, bg = bg },
	c = { fg = fg, bg = bg },
}

return {
	{ "lewis6991/gitsigns.nvim", enabled = false },
	{ "nvim-mini/mini.diff", enabled = false },
	{ "lukas-reineke/indent-blankline.nvim", enabled = false },
	{ "nvim-mini/mini.indentscope", enabled = false },
	{ "folke/snacks.nvim", optional = true, opts = { indent = { enabled = false }, scope = { enabled = false } } },
	{ "folke/noice.nvim", enabled = false },
	{ "akinsho/bufferline.nvim", enabled = false },
	{ "catppuccin/nvim", enabled = false },
	{ "ellisonleao/gruvbox.nvim", enabled = false },
	{ "folke/tokyonight.nvim", enabled = false },
	{ "LazyVim/LazyVim", optional = true, opts = { colorscheme = "default" } },

	---------------------------------------------------------------------------
	-- added plugins
	---------------------------------------------------------------------------

	-- treesitter: better syntax colors (needed for the blue/purple/green groups)
	{
		"nvim-treesitter/nvim-treesitter",
		opts = function(_, opts)
			opts.ensure_installed = opts.ensure_installed or {}
			vim.list_extend(opts.ensure_installed, {
				"c",
				"cpp",
				"lua",
				"python",
				"bash",
				"json",
				"yaml",
				"markdown",
				"markdown_inline",
				"vim",
				"vimdoc",
			})
		end,
	},

	-- show real colors for hex codes like #8fc4f5 (handy while editing this file)
	{
		"catgoose/nvim-colorizer.lua",
		event = "BufReadPre",
		opts = {
			user_default_options = { names = false, mode = "background" },
		},
	},

	-- fast motion: press s then two letters to jump
	{
		"folke/flash.nvim",
		optional = true,
		opts = { modes = { search = { enabled = false } } },
	},

	-- auto close brackets and quotes
	{ "nvim-mini/mini.pairs", optional = true, event = "VeryLazy", opts = {} },

	-- completion menu: text only, no icons, no borders, no auto docs, no ghost text
	{
		"saghen/blink.cmp",
		optional = true,
		opts = function(_, opts)
			opts.appearance = opts.appearance or {}
			opts.appearance.kind_icons = {}

			opts.completion = opts.completion or {}
			opts.completion.ghost_text = { enabled = false }
			opts.completion.documentation = { auto_show = false, window = { border = "none" } }
			opts.completion.menu = opts.completion.menu or {}
			opts.completion.menu.border = "none"
			opts.completion.menu.scrollbar = false
			opts.completion.menu.draw = opts.completion.menu.draw or {}
			opts.completion.menu.draw.columns = { { "label" } }

			opts.signature = { enabled = true, window = { border = "none", show_documentation = false } }
			return opts
		end,
	},

	-- diagnostics: no signs, no inline text, no inlay hints, just underlines
	{
		"neovim/nvim-lspconfig",
		optional = true,
		opts = function(_, opts)
			opts.diagnostics = {
				underline = true,
				update_in_insert = false,
				virtual_text = false,
				signs = false,
				severity_sort = true,
				float = { border = "none" },
			}
			opts.inlay_hints = { enabled = false }
			return opts
		end,
	},

	-- which-key: no icons, no border
	{ "folke/which-key.nvim", optional = true, opts = { icons = { mappings = false }, win = { border = "none" } } },

	-- statusline
	{
		"nvim-lualine/lualine.nvim",
		opts = function()
			return {
				options = {
					theme = {
						normal = flat,
						insert = flat,
						visual = flat,
						replace = flat,
						command = flat,
						inactive = flat,
					},
					globalstatus = true,
					component_separators = "",
					section_separators = "",
				},
				sections = {
					lualine_a = { "mode" },
					lualine_b = {},
					lualine_c = {
						{
							function()
								return "λ"
							end,
							padding = 2,
						},
						"filename",
					},
					lualine_x = { { "filetype", icons_enabled = false, padding = 3 } },
					lualine_y = {},
					lualine_z = { "location" },
				},
				tabline = {},
			}
		end,
	},
}
