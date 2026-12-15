-- ~/.config/nvim/lua/plugins/look.lua  (flat minimal look, colors matched to screenshot)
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

-- palette sampled from the screenshot
local bg = "#0b1013" -- near-black with a slight blue tint
local fg = "#d0d0d0" -- plain text, identifiers, macros
local dim = "#505050" -- line numbers, end-of-buffer
local orange = "#e09956" -- keywords: while / if / switch / case
local comment = "#8fa0ab" -- grey-blue comments
local string = "#c8665c" -- "%i DWORD fifo\n"
local number = "#d9585f" -- 0, ~0, 0xFFFF0000
local search_bg = "#f0b878" -- orange search highlight
local visual_bg = "#26323a"
local float_bg = "#141b20" -- popup menus / floats, slightly lighter than bg
local sel_bg = "#2c3840" -- selected completion item

local function apply_look()
	local set = vim.api.nvim_set_hl

	-- base surfaces
	for _, name in ipairs({
		"Normal",
		"NormalNC",
		"SignColumn",
		"StatusLine",
		"NeoTreeNormal",
		"NeoTreeNormalNC",
	}) do
		set(0, name, { fg = fg, bg = bg })
	end
	set(0, "LineNr", { fg = dim })
	set(0, "CursorLineNr", { fg = fg })
	set(0, "EndOfBuffer", { fg = dim })
	set(0, "WinSeparator", { fg = "#666666" })
	set(0, "Directory", { fg = "#7aafc4" })
	set(0, "Title", { fg = orange })

	-- syntax: only keywords, comments, strings and numbers get color
	for _, name in ipairs({
		"Identifier",
		"Function",
		"Type",
		"Constant",
		"Special",
		"Operator",
		"Delimiter",
		"Structure",
		"Typedef",
		"StorageClass",
		"Boolean",
		"Macro",
	}) do
		set(0, name, { fg = fg })
	end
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
	set(0, "String", { fg = string })
	set(0, "Character", { fg = string })
	set(0, "SpecialChar", { fg = string })
	set(0, "Number", { fg = number })
	set(0, "Float", { fg = number })

	-- treesitter groups that don't link back cleanly
	set(0, "@variable", { fg = fg })
	set(0, "@property", { fg = fg })
	set(0, "@constant", { fg = fg })
	set(0, "@constant.macro", { fg = fg })
	set(0, "@function.call", { fg = fg })
	set(0, "@type", { fg = fg })
	set(0, "@punctuation", { fg = fg })
	set(0, "@string.escape", { fg = string })
	set(0, "@comment", { fg = comment })

	-- search / selection like the screenshot (orange blocks)
	set(0, "Search", { fg = bg, bg = search_bg })
	set(0, "IncSearch", { fg = bg, bg = search_bg })
	set(0, "CurSearch", { fg = bg, bg = search_bg })
	set(0, "Visual", { bg = visual_bg })
	set(0, "MatchParen", { fg = orange, bold = true })

	-- floating windows and completion menu: flat, no borders, no icons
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
	set(0, "BlinkCmpLabelMatch", { fg = orange, bold = true })
	set(0, "BlinkCmpLabelDeprecated", { fg = dim, strikethrough = true })
	set(0, "BlinkCmpLabelDetail", { fg = dim })
	set(0, "BlinkCmpDoc", { fg = fg, bg = float_bg })
	set(0, "BlinkCmpDocBorder", { fg = float_bg, bg = float_bg })
	set(0, "BlinkCmpSignatureHelp", { fg = fg, bg = float_bg })
	set(0, "BlinkCmpSignatureHelpBorder", { fg = float_bg, bg = float_bg })
	set(0, "BlinkCmpSignatureHelpActiveParameter", { fg = orange, bold = true })
	set(0, "WhichKeyNormal", { fg = fg, bg = float_bg })

	-- diagnostics: plain underline, no colored signs or text
	for _, level in ipairs({ "Error", "Warn", "Info", "Hint", "Ok" }) do
		set(0, "Diagnostic" .. level, { fg = orange })
		set(0, "DiagnosticUnderline" .. level, { underline = true, sp = orange })
	end
end

-- No italic anywhere

local function remove_italic()
	for name, h in pairs(vim.api.nvim_get_hl(0, {})) do
		if not h.link then
			h.italic = false
			h.default = nil
			pcall(vim.api.nvim_set_hl, 0, name, h)
		end
	end
end

vim.api.nvim_create_autocmd("ColorScheme", {
	callback = function()
		apply_look()
		remove_italic()
	end,
})
-- again after plugins have added their own colors
vim.api.nvim_create_autocmd("User", {
	pattern = "VeryLazy",
	callback = vim.schedule_wrap(function()
		apply_look()
		remove_italic()
	end),
})
vim.cmd.colorscheme("default")

local flat = { a = { fg = fg, bg = bg, gui = "bold" }, b = { fg = fg, bg = bg }, c = { fg = fg, bg = bg } }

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
			opts.completion.menu.draw.columns = { { "label" } } -- label only, no icon / kind column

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
