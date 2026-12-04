return {
	"chikko80/error-lens.nvim",
	event = "BufRead",
	dependencies = {
		"nvim-telescope/telescope.nvim",
		"nvim-lua/plenary.nvim",
	},
	opts = {
		enabled = true,

		auto_adjust = {
			enable = true,
			fallback_bg_color = "#1e1e1e",
			step = 15,
			total = 25,
		},

		prefix = 4,

		colors = {
			error_fg = "#f7768e",
			warn_fg = "#e0af68",
			info_fg = "#7aa2f7",
			hint_fg = "#1abc9c",
		},
	},
	keys = {
		{ "<leader>el", "<cmd>ErrorLensToggle<cr>", desc = "Toggle ErrorLens" },
		{ "<leader>et", "<cmd>ErrorLensTelescope<cr>", desc = "Diagnostics list (Telescope)" },
	},
}
