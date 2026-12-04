-- ~/.config/nvim/lua/plugins/icons.lua
local function g(cp)
	return vim.fn.nr2char(cp)
end

return {
	-- Old icon plugin off: mini.icons replaces it everywhere
	{ "nvim-tree/nvim-web-devicons", enabled = false },

	{
		"nvim-mini/mini.icons",
		version = false,
		lazy = true,
		opts = {
			style = "glyph",

			-- Web dev + programming languages (extra / recolored on top of the built-ins)
			extension = {
				-- JavaScript / TypeScript
				js = { glyph = g(0xe74e), hl = "MiniIconsYellow" },
				mjs = { glyph = g(0xe74e), hl = "MiniIconsYellow" },
				cjs = { glyph = g(0xe74e), hl = "MiniIconsYellow" },
				jsx = { glyph = g(0xe7ba), hl = "MiniIconsCyan" },
				ts = { glyph = g(0xe628), hl = "MiniIconsAzure" },
				mts = { glyph = g(0xe628), hl = "MiniIconsAzure" },
				cts = { glyph = g(0xe628), hl = "MiniIconsAzure" },
				tsx = { glyph = g(0xe7ba), hl = "MiniIconsAzure" },

				-- Frameworks
				vue = { glyph = g(0xe6a0), hl = "MiniIconsGreen" },
				svelte = { glyph = g(0xe697), hl = "MiniIconsOrange" },

				-- Markup / styles
				html = { glyph = g(0xe736), hl = "MiniIconsOrange" },
				css = { glyph = g(0xe749), hl = "MiniIconsBlue" },
				scss = { glyph = g(0xe74b), hl = "MiniIconsPurple" },
				sass = { glyph = g(0xe74b), hl = "MiniIconsPurple" },
				less = { glyph = g(0xe758), hl = "MiniIconsBlue" },

				-- Data / docs
				json = { glyph = g(0xe60b), hl = "MiniIconsYellow" },
				md = { glyph = g(0xe73e), hl = "MiniIconsGrey" },
				graphql = { glyph = g(0xe662), hl = "MiniIconsPurple" },

				-- Languages
				c = { glyph = g(0xe61e), hl = "MiniIconsAzure" },
				h = { glyph = g(0xe61e), hl = "MiniIconsPurple" },
				cpp = { glyph = g(0xe61d), hl = "MiniIconsAzure" },
				hpp = { glyph = g(0xe61d), hl = "MiniIconsPurple" },
				py = { glyph = g(0xe73c), hl = "MiniIconsYellow" },
				lua = { glyph = g(0xe620), hl = "MiniIconsBlue" },
				rs = { glyph = g(0xe7a8), hl = "MiniIconsOrange" },
				go = { glyph = g(0xe627), hl = "MiniIconsCyan" },
				java = { glyph = g(0xe738), hl = "MiniIconsRed" },
				kt = { glyph = g(0xe634), hl = "MiniIconsPurple" },
				php = { glyph = g(0xe73d), hl = "MiniIconsPurple" },
				rb = { glyph = g(0xe739), hl = "MiniIconsRed" },
				swift = { glyph = g(0xe755), hl = "MiniIconsOrange" },
				dart = { glyph = g(0xe798), hl = "MiniIconsCyan" },
			},

			file = {
				[".keep"] = { glyph = g(0xf02b), hl = "MiniIconsGrey" },
				["Makefile"] = { glyph = g(0xe779), hl = "MiniIconsGrey" },
				["CMakeLists.txt"] = { glyph = g(0xe794), hl = "MiniIconsGreen" },
				["Dockerfile"] = { glyph = g(0xf308), hl = "MiniIconsAzure" },
				[".gitignore"] = { glyph = g(0xe702), hl = "MiniIconsRed" },
				[".gitconfig"] = { glyph = g(0xe702), hl = "MiniIconsRed" },
				[".zshrc"] = { glyph = g(0xe795), hl = "MiniIconsGreen" },
				[".bashrc"] = { glyph = g(0xe795), hl = "MiniIconsGreen" },
			},
		},

		-- Every plugin that asks for nvim-web-devicons gets mini.icons instead
		-- (neo-tree, telescope, lualine, bufferline)
		init = function()
			package.preload["nvim-web-devicons"] = function()
				require("mini.icons").mock_nvim_web_devicons()
				return package.loaded["nvim-web-devicons"]
			end
		end,

		config = function(_, opts)
			require("mini.icons").setup(opts)

			-- Clean, slightly brighter pastel colors
			local colors = {
				MiniIconsAzure = "#7fb4f0",
				MiniIconsBlue = "#8fa8f5",
				MiniIconsCyan = "#6fd6cc",
				MiniIconsGreen = "#a6e08f",
				MiniIconsGrey = "#d0d7db",
				MiniIconsOrange = "#f5b070",
				MiniIconsPurple = "#c2a0f0",
				MiniIconsRed = "#f58fa0",
				MiniIconsYellow = "#e6e070",
			}

			local function set_colors()
				for name, fg in pairs(colors) do
					vim.api.nvim_set_hl(0, name, { fg = fg })
				end
			end

			set_colors()
			-- Re-apply after any colorscheme change (look.lua repaints colors)
			vim.api.nvim_create_autocmd("ColorScheme", { callback = set_colors })
		end,
	},
}
