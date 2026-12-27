-- ~/.config/nvim/lua/plugins/look.lua
-- flat minimal look: tokyo night, no bold, no italic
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

-- set to true to use your terminal's background instead
local transparent = false

-- palette: tokyo night
local bg_solid = "#1a1b26"
local bg = transparent and "NONE" or bg_solid
local fg = "#c0caf5" -- plain text
local dim = "#3b4261" -- line numbers, end-of-buffer
local comment = "#565f89"

local red = "#f7768e" -- errors
local green = "#9ece6a" -- strings
local yellow = "#e0af68" -- parameters, warnings
local blue = "#7aa2f7" -- functions, directories
local purple = "#bb9af7" -- keywords
local cyan = "#7dcfff" -- preprocessor, modules
local teal = "#73daca" -- properties
local type_blue = "#2ac3de" -- types
local operator = "#89ddff" -- operators, punctuation
local orange = "#ff9e64" -- numbers, constants

local search_bg = "#3d59a1"
local search_fg = "#c0caf5"
local visual_bg = "#283457"
local float_bg = "#16161e" -- popups stay solid so they are readable
local sel_bg = "#343a55"

local function apply_look()
	local set = vim.api.nvim_set_hl
	local function paint(color, names)
		for _, name in ipairs(names) do
			set(0, name, { fg = color })
		end
	end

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
	set(0, "CursorLineNr", { fg = yellow, bg = bg })
	set(0, "EndOfBuffer", { fg = dim, bg = bg })
	set(0, "WinSeparator", { fg = "#414868", bg = bg })

	-- syntax
	paint(fg, { "Identifier", "@variable" })
	paint(yellow, { "@variable.parameter" })
	paint(teal, { "@property", "@variable.member" })
	paint(
		blue,
		{ "Function", "@function", "@function.call", "@function.method", "@function.method.call", "Directory", "Title" }
	)
	paint(purple, { "Statement", "Keyword", "Conditional", "Repeat", "Label", "Exception", "@keyword", "@constructor" })
	paint(type_blue, { "Type", "Structure", "Typedef", "StorageClass", "Special", "@type", "@type.builtin" })
	paint(green, { "String", "Character", "@string" })
	paint(orange, { "Constant", "Boolean", "Number", "Float", "@constant", "@constant.builtin", "@number", "@boolean" })
	paint(cyan, { "PreProc", "Include", "Define", "PreCondit", "Macro", "@constant.macro", "@module" })
	paint(operator, { "Operator", "Delimiter", "@punctuation", "SpecialChar", "@string.escape" })
	paint(comment, { "Comment", "@comment" })

	-- search / selection
	set(0, "Search", { fg = search_fg, bg = search_bg })
	set(0, "IncSearch", { fg = bg_solid, bg = orange })
	set(0, "CurSearch", { fg = bg_solid, bg = orange })
	set(0, "Visual", { bg = visual_bg })
	set(0, "MatchParen", { fg = orange, underline = true })

	-- floating windows and completion menu
	for _, name in ipairs({ "NormalFloat", "FloatBorder", "FloatTitle", "Pmenu", "PmenuSbar", "PmenuThumb" }) do
		set(0, name, { fg = fg, bg = float_bg })
	end
	set(0, "PmenuSel", { fg = "#c0caf5", bg = sel_bg })
	set(0, "PmenuKind", { fg = comment, bg = float_bg })
	set(0, "PmenuExtra", { fg = comment, bg = float_bg })
	set(0, "BlinkCmpMenu", { fg = fg, bg = float_bg })
	set(0, "BlinkCmpMenuBorder", { fg = float_bg, bg = float_bg })
	set(0, "BlinkCmpMenuSelection", { fg = "#c0caf5", bg = sel_bg })
	set(0, "BlinkCmpLabel", { fg = fg })
	set(0, "BlinkCmpLabelMatch", { fg = orange })
	set(0, "BlinkCmpLabelDeprecated", { fg = comment, strikethrough = true })
	set(0, "BlinkCmpLabelDetail", { fg = comment })
	set(0, "BlinkCmpDoc", { fg = fg, bg = float_bg })
	set(0, "BlinkCmpDocBorder", { fg = float_bg, bg = float_bg })
	set(0, "BlinkCmpSignatureHelp", { fg = fg, bg = float_bg })
	set(0, "BlinkCmpSignatureHelpBorder", { fg = float_bg, bg = float_bg })
	set(0, "BlinkCmpSignatureHelpActiveParameter", { fg = orange, underline = true })
	set(0, "WhichKeyNormal", { fg = fg, bg = float_bg })

	-- diagnostics: underline only
	for kind, color in pairs({ Error = red, Warn = yellow, Info = blue, Hint = teal, Ok = green }) do
		set(0, "Diagnostic" .. kind, { fg = color })
		set(0, "DiagnosticUnderline" .. kind, { underline = true, sp = color })
	end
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
	{ "folke/tokyonight.nvim", enabled = false }, -- colors are defined above, no plugin needed
	{ "LazyVim/LazyVim", optional = true, opts = { colorscheme = "default" } },

	---------------------------------------------------------------------------
	-- added plugins
	---------------------------------------------------------------------------

	-- treesitter: better syntax colors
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

	-- show real colors for hex codes like #7aa2f7 (handy while editing this file)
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
