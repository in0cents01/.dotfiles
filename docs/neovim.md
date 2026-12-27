# Neovim

Neovim is configured on top of [LazyVim](https://github.com/LazyVim/LazyVim),
bootstrapped by `lazy.nvim`. Entry point: `nvim/init.lua` → `require("config.lazy")`.

## Layout

```
nvim/
├── init.lua                     # entry: require("config.lazy")
├── lazyvim.json                 # LazyVim state (no extras enabled)
├── lazy-lock.json               # plugin version lockfile
├── stylua.toml                  # formatter config (2-space, 120 cols)
├── logo.jpeg                    # dashboard logo (rendered with chafa)
└── lua/
    ├── config/
    │   ├── lazy.lua             # lazy.nvim bootstrap + plugin spec
    │   ├── options.lua          # extra editor options
    │   ├── keymaps.lua          # extra keymaps
    │   └── autocmds.lua         # extra autocmds
    └── plugins/
        ├── blink.lua            # blink.cmp completion
        ├── bufferline.lua       # buffer bar
        ├── colorschemes.lua     # theme plugins (lazy-loaded)
        ├── comments.lua         # Comment.nvim + commentstring
        ├── dashboard.lua        # snacks dashboard (chafa logo)
        ├── debuging.lua         # DAP debugging (VS Code style)
        ├── disable_cursor.lua   # disables smear-cursor + LazyVim news
        ├── editor.lua           # neo-tree, code_runner, treesitter, gitsigns, LSP, mason
        ├── errorlens.lua        # error-lens diagnostics + trouble.nvim
        ├── jubpyter.lua         # Jupyter notebooks (jupytext + molten)
        ├── lspconfig.lua        # nvim-lspconfig + mason-lspconfig
        ├── markdown.lua         # render-markdown, markdown-preview, bullets
        ├── marks.lua            # marks.nvim
        ├── mason.lua            # Mason tools + more LSP servers
        ├── neo-tree.lua         # neo-tree look overrides
        ├── new_runner.lua       # code_runner spec (duplicate of editor.lua)
        ├── snack.lua            # disables snacks explorer (neo-tree is used)
        ├── telescope.lua        # Telescope pickers
        ├── webdev-icon.lua      # mini.icons replaces nvim-web-devicons
        ├── yazi.lua             # yazi.nvim file manager
        ├── colorscheme/         # alternate look variants (not auto-loaded, see below)
        └── ftplguins/           # older Jupyter copy (not auto-loaded)
```

## Core configuration

### `lua/config/lazy.lua`

- Clones and prepends `lazy.nvim` if missing (`--filter=blob:none --branch=stable`).
- Imports `lazyvim.plugins` and every spec in `lua/plugins/`.
- Globally strips italic styles from `tokyonight` and, on every `ColorScheme`
  change, clears the `italic` attribute from all highlight groups.
- `install.colorscheme` falls back to `tokyonight` / `habamax`.
- Update checker enabled (no notifications).
- Disables the built-in `gzip`, `tarPlugin`, `tohtml`, `tutor`, `zipPlugin`
  plugins (keeps netrw/matchit/matchparen).

### `lua/config/options.lua`

```lua
vim.o.winborder = "single"
vim.opt.completeopt = { "menu", "menuone", "noinsert", "popup" }
```

### `lua/config/autocmds.lua`

Removes the `italic` attribute from all highlight groups on every `ColorScheme`
event (complements the cleanup in `lazy.lua`).

### `lua/config/keymaps.lua`

- `jj` in insert mode exits to Normal mode.
- `y`/`yy`/`yw`/`y$` and `p`/`P` use the system clipboard register `+`.
- `<C-d>` / `<C-g>` half-page scroll that keeps the cursor centered.

See [Keymaps](keymaps.md) for the complete list.

## Plugin inventory

### Colorschemes and look

`colorschemes.lua` registers many colorscheme plugins (lazy-loaded,
`priority = 1000`) so they are all available for switching:
bamboo, aether, ethereal, hackerman, vantablack, white, catppuccin,
everforest, flexoki, gruvbox, kanagawa, matteblack, monokai-pro, nightfox,
rose-pine, ashen, tokyonight, miasma, retro-82, lumon.

Italics are turned off in catppuccin, kanagawa, rose-pine and tokyonight, and
globally by the `ColorScheme` autocmds above.

`lua/plugins/colorscheme/` holds five complete alternate "look" variants:

| File | Description |
| --- | --- |
| `dark.lua` / `dark+.lua` | Flat dark look, soft blue/orange/purple/green, transparent background |
| `light.lua` | Light palette variant |
| `gruvbox.lua` | Gruvbox dark look |
| `tokyonight.lua` | Tokyo Night look |

Each variant sets options (number, relativenumber, no cursorline, statusline
on 3, etc.), highlight groups, a statusline config, and calls
`vim.cmd.colorscheme("default")`.

> **Note**: `lazy.nvim` only auto-imports subdirectories that contain an
> `init.lua`. These files are **kept as templates and are not loaded**
> automatically. To use one, copy/move it into `lua/plugins/` (e.g.
> `lua/plugins/look.lua`).

### Completion

- **blink.cmp** (`blink.lua`, plus options in `editor.lua`):
  sources `lsp`, `path`, `snippets`, `buffer`; auto-show menu and docs;
  `<CR>` accept, `<Tab>`/`<S-Tab>` select next/prev; rounded borders.

### Navigation and search

- **Telescope** (`telescope.lua`) with `fzf-native` and `ui-select` extensions:
  find files, live grep, buffers, oldfiles, help tags, diagnostics, keymaps,
  document symbols, buffer fuzzy find, Neovim config files.
- **neo-tree** (`editor.lua`, `neo-tree.lua`): file explorer with git status,
  libuv file watcher, follow current file, dotfiles and gitignored files shown.
- **yazi.nvim** (`yazi.lua`): floating yazi file manager.
- **bufferline** (`bufferline.lua`): buffer bar, thin separators, custom dark
  highlights, neo-tree offset.
- **marks.nvim** (`marks.lua`): default mappings, cyclic marks, bookmark signs.

### LSP, Mason and diagnostics

- **nvim-lspconfig** (`lspconfig.lua`): auto-installs and enables
  `lua_ls`, `clangd`, `pyright`, `bashls` via `mason-lspconfig`;
  configures `lua_ls` and `clangd --background-index --clang-tidy`;
  diagnostics: virtual text off (error-lens draws it), underline, E/W/I/H signs,
  rounded float with source.
- **Mason** (`mason.lua`, `editor.lua`): installs formatters, linters and LSP
  servers. The server list covers Lua, C/C++, Python, JS/TS (plus ESLint,
  Tailwind, Svelte, Astro, GraphQL, Emmet), Go, Rust, Java, Kotlin, C#, PHP,
  Ruby, Bash, Elixir, OCaml, Zig, CMake, Docker, Terraform, SQL, YAML, TOML,
  Markdown, XML, Vimscript. Tools include `stylua`, `prettier`, `ruff`,
  `shfmt`, `clang-format`, `taplo`, `sqlfluff`, `eslint_d`, `shellcheck`,
  `hadolint`, `markdownlint-cli2`, `stylelint`, `yamllint`, `cpplint`,
  `black`, `gofumpt`, `sql-formatter`.
- **error-lens style diagnostics** (`errorlens.lua`): inline virtual-text
  diagnostics with fixed colors (Error `#e51400`, Warn `#bf8803`,
  Info `#1a85ff`, Hint `#008000`), sign column squares (`■`), rounded float.
- **trouble.nvim** (`errorlens.lua`): all/buffer diagnostics lists.

### Git

- **gitsigns.nvim** (`editor.lua`): `+`, `~`, `_`, `‾` signs, hunk navigation
  and leader maps for preview/stage/reset/blame/diff.

### Code runner

- **code_runner.nvim** (`editor.lua`, `new_runner.lua`): terminal split at the
  bottom (15 lines). `python3`, `node`, `ts-node`, `lua`, `bash`, `gcc`/`g++`
  (C/C++), `cargo run` (Rust), `go run`, `javac`/`java`, `php`, `ruby`,
  `xdg-open` (HTML), `jq` (JSON).
  `<F6>` or `<leader>rr` saves and runs; `<leader>rf` runs the file;
  `<leader>rc` closes the runner.

### Debugging (DAP)

`debuging.lua` configures **nvim-dap** + **nvim-dap-ui** +
**nvim-dap-virtual-text** + **nvim-dap-python** + **mason-nvim-dap**.

- Adapters auto-installed by Mason: `debugpy` (Python), `codelldb` (C/C++/Rust),
  `delve` (Go), `js-debug-adapter` (JS/TS), `bash-debug-adapter` (Bash),
  `java-debug-adapter` (Java), `netcoredbg` (C#), `php-debug-adapter` (PHP).
- Python uses the debugpy venv installed by Mason; C/C++/Rust prompt for the
  executable path at launch.
- dap-ui layout: left sidebar (scopes, watches, call stack, breakpoints) and
  bottom deck (repl + console), VS Code-style toolbar, rounded floating windows.
- Virtual text shows inline values (`commented = true`, at end of line).
- Panel opens automatically when debugging starts and closes when it ends.
- Signs: `●` breakpoint, `◆` conditional breakpoint, `◆` logpoint, `○` rejected,
  `▶` current line with yellow line highlight.

### Jupyter notebooks

`jubpyter.lua` gives a VS Code-style notebook workflow for `.ipynb` and
`# %%` Python files.

- **jupytext.nvim**: opens `.ipynb` as percent-format Python (`style = "percent"`,
  `output_extension = "py"`, `force_ft = "python"`). Empty `.ipynb` files are
  seeded with valid notebook JSON first.
- **molten-nvim**: runs the Python kernel and renders outputs inline as
  virtual text (max 100 lines), output window max height 40, text-only
  output (`molten_image_provider = "none"`), border highlights.
- Cells are marked with `# %%` (or `#%%`); markdown cells use `# %% [markdown]`.
- A window **winbar toolbar** appears on notebook buffers with clickable
  Run / Next / All / New / Stop / Restart buttons plus cell counter and kernel
  status.
- First run starts a `python3` kernel automatically; queued cells are evaluated
  once the `MoltenKernelReady` event fires.
- On save, `MoltenExportOutput!` writes outputs back into the `.ipynb`; on
  open, saved outputs are imported back once the kernel is ready.
- If `~/.venvs/nvim/bin/python` exists it becomes `python3_host_prog` and its
  `bin` is added to `PATH` so the `jupytext` CLI is found.

Keybindings (buffer-local, see [Keymaps](keymaps.md#jupyter-cells)):

| Key | Action |
| --- | --- |
| `F6` | Run current cell |
| `F7` | Run current cell and jump to next |
| `F8` | Run all cells |
| `F9` | Insert new code cell |
| `<C-s>` | Save notebook |
| `<leader>jo` | Open cell output |
| `<leader>jd` | Delete cell output |
| `<leader>ji` | Interrupt kernel |
| `<leader>jr` | Restart kernel |
| `]c` / `[c` | Next / previous cell marker |

### Markdown

`markdown.lua`:

- **render-markdown.nvim**: renders headings, tables, code blocks and
  checkboxes inside the buffer. Markdown buffers get wrap, linebreak,
  breakindent, spell (`en_us`), `conceallevel = 2`, and screen-line `j`/`k`.
- **markdown-preview.nvim**: live browser preview, auto-starts when opening a
  markdown file and auto-closes when leaving the buffer.
- **bullets.vim**: auto-continues lists and toggles checkboxes.

### Treesitter

`editor.lua` ensures parsers for: bash, c, cpp, cmake, css, dockerfile, go,
gomod, gosum, html, java, javascript, json, json5, kotlin, latex, lua, luadoc,
make, markdown, markdown_inline, php, python, query, regex, ruby, rust, sql,
toml, tsx, typescript, vim, vimdoc, vue, xml, yaml, zig.

### Dashboard and icons

- **dashboard.lua**: snacks dashboard with a `chafa`-rendered `logo.jpeg`
  (25x15 cells), key hints and startup info.
- **snack.lua**: disables the snacks explorer so neo-tree is the explorer.
- **webdev-icon.lua**: disables `nvim-web-devicons` and uses **mini.icons**
  with custom glyphs/colors for web and language files; mocks
  `nvim-web-devicons` so other plugins pick up mini.icons.

### Disabled

`disable_cursor.lua` disables the LazyVim news popup and `smear-cursor.nvim`.

## Notes

- `lua/plugins/ftplguins/jupyter.lua` is an older copy of the Jupyter config.
  Because the directory has no `init.lua`, `lazy.nvim` does not import it; the
  active file is `lua/plugins/jubpyter.lua`.
- `new_runner.lua` repeats the `code_runner` spec also present in `editor.lua`.
- `nvim/lazy-lock.json` pins plugin revisions; use `:Lazy restore` to sync.
