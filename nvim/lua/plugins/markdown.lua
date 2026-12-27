-- ~/.config/nvim/lua/plugins/markdown.lua
-- Markdown support for Neovim 0.10+ with lazy.nvim

return {
	-- Render headings, tables, code blocks and checkboxes inside Neovim
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = { "markdown" },
		dependencies = { "echasnovski/mini.icons" },
		init = function()
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("markdown_settings", { clear = true }),
				pattern = "markdown",
				callback = function(event)
					local opt = vim.opt_local
					opt.wrap = true
					opt.linebreak = true
					opt.breakindent = true
					opt.spell = true
					opt.spelllang = { "en_us" }
					opt.conceallevel = 2

					-- Move by screen line on wrapped text
					local map = vim.keymap.set
					map("n", "j", "v:count == 0 ? 'gj' : 'j'", { buffer = event.buf, expr = true })
					map("n", "k", "v:count == 0 ? 'gk' : 'k'", { buffer = event.buf, expr = true })
				end,
			})
		end,
		opts = {
			heading = { sign = false },
			code = { sign = false, width = "block", right_pad = 2 },
			latex = { enabled = false },
		},
		keys = {
			{ "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Toggle rendering" },
		},
	},

	-- Live preview in the browser
	{
		"iamcco/markdown-preview.nvim",
		cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
		ft = { "markdown" },
		init = function()
			vim.g.mkdp_auto_start = 1 -- open the browser when a markdown file opens
			vim.g.mkdp_auto_close = 1 -- close the preview when you leave the buffer
			vim.g.mkdp_echo_preview_url = 1 -- show the URL in case no browser opens
			vim.g.mkdp_browser = "" -- "" = system default, or e.g. "firefox"
		end,
		build = function()
			require("lazy").load({ plugins = { "markdown-preview.nvim" } })
			vim.fn["mkdp#util#install"]()
		end,
		keys = {
			{ "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "Browser preview" },
		},
	},

	-- Continue lists automatically and toggle checkboxes
	{
		"bullets-vim/bullets.vim",
		ft = { "markdown", "text", "gitcommit" },
		init = function()
			vim.g.bullets_enabled_file_types = { "markdown", "text", "gitcommit" }
		end,
		keys = {
			{ "<leader>mx", "<cmd>ToggleCheckbox<cr>", ft = "markdown", desc = "Toggle checkbox" },
		},
	},
}
