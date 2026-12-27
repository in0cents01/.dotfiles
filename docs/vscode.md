# VS Code

Config: [`.vscode/settings.json`](../.vscode/settings.json) →
`~/.config/Code/User/settings.json` (Linux; use the equivalent user settings
path on other platforms).

## Editor

| Setting | Value |
| --- | --- |
| Font | size 12, weight 300, ligatures on (terminal also 12/300) |
| Tab size | 2 |
| Word wrap | On, word separators keep `-` |
| Line numbers / relative | Line numbers on, no relative numbers |
| Format on save | On, default formatter `esbenp.prettier-vscode` (single quotes) |
| Minimap, folding, glyph margin, code lens | Off |
| Bracket pair colorization, indentation guides, whitespace render | Off |
| Cursor | Line, smooth blinking, smooth caret animation; 8 surrounding lines |
| Scrolling | Smooth editor/list/terminal scrolling, wheel sensitivity 0.8, fast scroll 5 |
| Line highlight | All, occurrences highlight off |
| Files | Trim trailing whitespace; exclude `node_modules`, `package-lock.json`, `*.js` next to a `.ts` |

## Appearance

- Color theme: **Dark+**.
- Icon theme: **vscode-great-icons**.
- Breadcrumbs on, command center off, zoom level 1.
- TextMate token customizations: italic comments/types, underlined type names,
  colored inherited classes and parameters, bold markdown headings, italic
  markdown quotes, etc.

## Vim extension (vscodevim)

- `vim.useSystemClipboard: true`, `vim.timeout: 200`, Ctrl keys enabled
  (`<C-a>` handled by VSCode).
- Insert: `jj` → `<Esc>` then cursor right.
- Normal: `vn` → `vg_y`, `fd` → Go to source definition, `df` → `gd`,
  `dn` → `dg_`.
- `<C-n>` clears search highlight; `<C-d>` / `<C-u>` move 15 wrapped lines.
- Visual `p` pastes from clipboard.
- Highlighted yank for 150 ms; block cursor in normal/visual, line in insert.

## Misc

- Terminal: copy on selection, cursor blinking, bold text not drawn in bright
  colors, default macOS profile `zsh`.
- Telemetry off, `files.trimTrailingWhitespace: true`, explorer compact folders
  off.
