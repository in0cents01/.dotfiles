return {
	{
		"mason-org/mason.nvim",
		opts = {
			ui = {
				border = "rounded",
				icons = {
					package_installed = "■",
					package_pending = "■",
					package_uninstalled = "□",
				},
			},
			ensure_installed = {
				"tree-sitter-cli",
				"prettier",
				"stylua",
				"shfmt",
				"clang-format",
				"ruff",
				"google-java-format",
				"taplo",
				"sqlfluff",
				"eslint_d",
				"shellcheck",
				"hadolint",
				"markdownlint-cli2",
				"stylelint",
				"yamllint",
				"cpplint",
				"codelldb",
				"debugpy",
				"js-debug-adapter",
			},
		},
	},

	{
		"neovim/nvim-lspconfig",
		opts = {
			servers = {
				html = {},
				cssls = {},
				ts_ls = {},
				tailwindcss = {},
				jsonls = {},
				eslint = {},
				svelte = {},
				astro = {},
				graphql = {},
				emmet_language_server = {
					filetypes = { "html", "css", "scss", "javascriptreact", "typescriptreact" },
				},

				clangd = {
					cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=never" },
				},
				cmake = {},
				rust_analyzer = {},
				gopls = {},
				zls = {},

				kotlin_language_server = {},
				omnisharp = {},

				pyright = {},
				lua_ls = {
					settings = {
						Lua = {
							diagnostics = { globals = { "vim" } },
							workspace = { checkThirdParty = false },
						},
					},
				},
				bashls = {},
				intelephense = {},
				ruby_lsp = {},
				vimls = {},

				elixirls = {},
				ocamllsp = {},

				yamlls = {},
				taplo = {},
				marksman = {},
				lemminx = {},
				dockerls = {},
				docker_compose_language_service = {},
				terraformls = {},

				sqls = {},
			},
		},
	},
}
