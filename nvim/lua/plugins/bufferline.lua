-- ~/.config/nvim/lua/plugins/bufferline.lua
return {
	"akinsho/bufferline.nvim",
	version = "*",
	event = "VeryLazy",
	dependencies = { "nvim-tree/nvim-web-devicons" }, -- served by mini.icons
	keys = {
		{ "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Pin buffer" },
		{ "<leader>bo", "<cmd>BufferLineCloseOthers<cr>", desc = "Close other buffers" },
	},
	opts = {
		options = {
			mode = "buffers",
			color_icons = true,
			show_buffer_icons = true,
			show_buffer_close_icons = false,
			show_close_icon = false,
			modified_icon = "●",
			separator_style = "thin",
			indicator = { style = "none" },
			diagnostics = false,
			always_show_bufferline = true,
			offsets = {
				{ filetype = "neo-tree", text = "", separator = true },
			},
		},
		highlights = {
			fill = { bg = "#252525" },
			background = { fg = "#5c5c5c", bg = "#252525" },
			buffer_visible = { fg = "#8a8a8a", bg = "#252525" },
			buffer_selected = { fg = "#ffffff", bg = "#3a3a3a", bold = true, italic = false },
			separator = { fg = "#252525", bg = "#252525" },
			separator_visible = { fg = "#252525", bg = "#252525" },
			separator_selected = { fg = "#252525", bg = "#3a3a3a" },
			modified = { fg = "#c4a882", bg = "#252525" },
			modified_visible = { fg = "#c4a882", bg = "#252525" },
			modified_selected = { fg = "#c4a882", bg = "#3a3a3a" },
			duplicate = { fg = "#5c5c5c", bg = "#252525", italic = false },
			duplicate_visible = { fg = "#5c5c5c", bg = "#252525", italic = false },
			duplicate_selected = { fg = "#8a8a8a", bg = "#3a3a3a", italic = false },
			offset_separator = { fg = "#3c3c3c", bg = "#1e1e1e" },
		},
	},
}
