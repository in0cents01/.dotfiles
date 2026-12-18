return {
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = { "markdown" },
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
			"nvim-tree/nvim-web-devicons",
		},
		opts = {
			file_types = { "markdown" },
			render_modes = { "n", "c", "t" },
			heading = { sign = false, position = "inline" },
			code = {
				sign = false,
				width = "block",
				right_pad = 1,
				border = "thin",
			},
			checkbox = {
				unchecked = { icon = "󰄱 " },
				checked = { icon = "󰱒 " },
			},
			pipe_table = { preset = "round" },
			latex = { enabled = true },
		},
		keys = {
			{ "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", desc = "Markdown: toggle render" },
		},
	},

	{
		"iamcco/markdown-preview.nvim",
		ft = { "markdown" },
		cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
		build = function()
			require("lazy").load({ plugins = { "markdown-preview.nvim" } })
			vim.fn["mkdp#util#install"]()
		end,
		init = function()
			vim.g.mkdp_filetypes = { "markdown" }
			vim.g.mkdp_auto_close = 1
			vim.g.mkdp_theme = "dark"
			vim.g.mkdp_echo_preview_url = 1
		end,
		keys = {
			{ "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", desc = "Markdown: browser preview" },
		},
	},

	{
		"bullets-vim/bullets.vim",
		ft = { "markdown", "text" },
		init = function()
			vim.g.bullets_enabled_file_types = { "markdown", "text" }
			vim.g.bullets_checkbox_markers = " .oOX"
		end,
	},
	{
		"dhruvasagar/vim-table-mode",
		ft = { "markdown" },
		init = function()
			vim.g.table_mode_corner = "|"
		end,
		keys = {
			{ "<leader>mt", "<cmd>TableModeToggle<cr>", desc = "Markdown: table mode" },
		},
	},
	{
		"HakonHarnes/img-clip.nvim",
		ft = { "markdown" },
		opts = {
			default = {
				dir_path = "assets",
				relative_to_current_file = true,
				prompt_for_file_name = true,
				use_absolute_path = false,
			},
		},
		keys = {
			{ "<leader>mi", "<cmd>PasteImage<cr>", desc = "Markdown: paste image" },
		},
	},

	{
		"nvim-treesitter/nvim-treesitter",
		opts = function(_, opts)
			opts.ensure_installed = opts.ensure_installed or {}
			vim.list_extend(opts.ensure_installed, {
				"markdown",
				"markdown_inline",
				"html",
				"latex",
				"yaml",
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		opts = { servers = { marksman = {} } },
	},
	{
		"stevearc/conform.nvim",
		optional = true,
		opts = { formatters_by_ft = { markdown = { "prettier" } } },
	},
	{
		"mfussenegger/nvim-lint",
		optional = true,
		opts = { linters_by_ft = { markdown = { "markdownlint-cli2" } } },
	},

	{
		"nvim-lua/plenary.nvim",
		lazy = false,
		config = function()
			vim.api.nvim_create_autocmd("FileType", {
				pattern = "markdown",
				group = vim.api.nvim_create_augroup("MarkdownPowerhouse", { clear = true }),
				callback = function(ev)
					local o = vim.opt_local
					o.wrap = true
					o.linebreak = true
					o.breakindent = true
					o.spell = true
					o.spelllang = "en_us"
					o.conceallevel = 2
					o.foldmethod = "expr"
					o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
					o.foldlevel = 99

					local map = function(lhs, rhs, desc, mode)
						vim.keymap.set(mode or "n", lhs, rhs, { buffer = ev.buf, desc = desc })
					end
					map("j", "gj", "Down (visual)")
					map("k", "gk", "Up (visual)")
					map("<C-b>", 'c**<C-r>"**<Esc>', "Bold", "v")
					map("<C-i>", 'c*<C-r>"*<Esc>', "Italic", "v")
					map("<C-k>", 'c[<C-r>"]()<Left>', "Link", "v")
					map("<leader>mx", function()
						local line = vim.api.nvim_get_current_line()
						if line:match("%[ %]") then
							line = line:gsub("%[ %]", "[x]", 1)
						elseif line:match("%[[xX]%]") then
							line = line:gsub("%[[xX]%]", "[ ]", 1)
						end
						vim.api.nvim_set_current_line(line)
					end, "Toggle checkbox")
				end,
			})
		end,
	},
}
