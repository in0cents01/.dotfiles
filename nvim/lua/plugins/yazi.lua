-- ~/.config/nvim/lua/plugins/yazi.lua
return {
	"mikavilpas/yazi.nvim",
	version = "*",
	event = "VeryLazy",
	dependencies = {
		{ "nvim-lua/plenary.nvim", lazy = true },
	},
	keys = {
		{ "<leader>-", mode = { "n", "v" }, "<cmd>Yazi<cr>", desc = "Yazi at current file" },
		{ "<leader>yw", "<cmd>Yazi cwd<cr>", desc = "Yazi in working directory" },
		{ "<leader>yt", "<cmd>Yazi toggle<cr>", desc = "Resume last Yazi session" },
	},
	opts = {
		open_for_directories = false, -- keep neo-tree for `nvim .`
		floating_window_scaling_factor = 0.9,
		yazi_floating_window_border = "rounded",
		keymaps = {
			show_help = "<f1>",
			open_file_in_vertical_split = "<c-v>",
			open_file_in_horizontal_split = "<c-x>",
			open_file_in_tab = "<c-t>",
			grep_in_directory = "<c-s>",
			change_working_directory = "<c-\\>",
		},
	},
}
