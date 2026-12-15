local styles = {
	["// %s"] = {
		"c",
		"cpp",
		"cs",
		"java",
		"rust",
		"go",
		"javascript",
		"typescript",
		"javascriptreact",
		"typescriptreact",
		"php",
		"kotlin",
		"zig",
		"swift",
		"scala",
		"dart",
		"groovy",
		"objc",
		"objcpp",
		"cuda",
		"proto",
		"glsl",
		"hlsl",
		"solidity",
		"d",
		"jsonc",
		"json5",
		"gradle",
		"scss",
		"less",
		"prisma",
		"verilog",
		"systemverilog",
		"fsharp",
		"pascal",
		"wgsl",
		"v",
		"odin",
		"haxe",
		"apex",
	},
	["# %s"] = {
		"python",
		"sh",
		"bash",
		"zsh",
		"fish",
		"yaml",
		"toml",
		"ruby",
		"perl",
		"dockerfile",
		"make",
		"cmake",
		"r",
		"julia",
		"nim",
		"elixir",
		"conf",
		"gitconfig",
		"gitcommit",
		"ps1",
		"tcl",
		"awk",
		"nix",
		"terraform",
		"hcl",
		"crystal",
		"just",
		"meson",
		"coffee",
		"graphql",
		"nginx",
		"gdscript",
		"tmux",
		"starlark",
		"sed",
	},
	["-- %s"] = {
		"lua",
		"sql",
		"mysql",
		"plsql",
		"pgsql",
		"haskell",
		"cabal",
		"ada",
		"elm",
		"vhdl",
		"purescript",
		"lean",
		"idris",
		"agda",
		"applescript",
	},
	["<!-- %s -->"] = {
		"html",
		"xml",
		"markdown",
		"svg",
		"xhtml",
		"xsl",
		"svelte",
		"astro",
		"vue",
		"rmd",
		"quarto",
		"mdx",
	},
	["/* %s */"] = { "css", "stylus" },
	["% %s"] = { "tex", "latex", "plaintex", "bib", "matlab", "octave", "erlang", "prolog" },
	["; %s"] = { "lisp", "clojure", "scheme", "racket", "fennel", "asm", "nasm", "ini", "wat" },
	['" %s'] = { "vim" },
	["' %s"] = { "vb", "vbnet", "plantuml" },
	["REM %s"] = { "dosbatch" },
	["(* %s *)"] = { "ocaml", "sml", "coq" },
	["! %s"] = { "fortran" },
	["{# %s #}"] = { "jinja", "jinja2", "htmldjango", "twig" },
	["{{-- %s --}}"] = { "blade" },
	["<%# %s %>"] = { "eruby", "ejs" },
}

return {
	{
		"JoosepAlviste/nvim-ts-context-commentstring",
		lazy = true,
		init = function()
			vim.g.skip_ts_context_commentstring_module = true
		end,
		opts = { enable_autocmd = false },
	},
	{
		"numToStr/Comment.nvim",
		event = { "BufReadPost", "BufNewFile" },
		dependencies = { "JoosepAlviste/nvim-ts-context-commentstring" },
		config = function()
			require("Comment").setup({
				padding = true,
				sticky = true,
				ignore = "^$",
				mappings = { basic = true, extra = true },
				pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
			})

			vim.api.nvim_create_autocmd("FileType", {
				pattern = "*",
				callback = function()
					if vim.bo.commentstring == "" then
						vim.bo.commentstring = "# %s"
					end
				end,
			})

			for commentstring, filetypes in pairs(styles) do
				vim.api.nvim_create_autocmd("FileType", {
					pattern = filetypes,
					callback = function()
						vim.bo.commentstring = commentstring
					end,
				})
			end

			local map = vim.keymap.set
			local opts = { remap = true, silent = true }
			map("x", "//", "<Plug>(comment_toggle_linewise_visual)", opts)
			map("n", "//", "<Plug>(comment_toggle_linewise_current)", opts)
			map("n", "<leader>/", "<Plug>(comment_toggle_linewise_current)", opts)
			map("x", "<leader>/", "<Plug>(comment_toggle_linewise_visual)", opts)
		end,
	},
}
