-- ~/.config/nvim/lua/plugins/marks.lua
return {
	"chentoast/marks.nvim",
	event = "VeryLazy",
	opts = {
		default_mappings = true,
		builtin_marks = { ".", "<", ">", "^" },
		cyclic = true,
		force_write_shada = false,
		refresh_interval = 250,
		sign_priority = { lower = 10, upper = 15, builtin = 8, bookmark = 20 },
		excluded_filetypes = { "neo-tree", "lazy", "mason", "TelescopePrompt" },
		bookmark_0 = { sign = "⚑", virt_text = "bookmark", annotate = false },
		mappings = {},
	},
}
