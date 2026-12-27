# Keymaps

The leader key is **Space** (LazyVim default). These are the keymaps defined by
this configuration on top of LazyVim's defaults.

## Editing

| Mode | Key | Action | Defined in |
| --- | --- | --- | --- |
| Insert | `jj` | Exit insert mode | `config/keymaps.lua` |
| Visual | `y` | Copy selection to system clipboard | `config/keymaps.lua` |
| Normal | `yy` | Copy entire line to system clipboard | `config/keymaps.lua` |
| Normal | `yw` | Copy word to system clipboard | `config/keymaps.lua` |
| Normal | `y$` | Copy to end of line to system clipboard | `config/keymaps.lua` |
| Normal | `p` / `P` | Paste from system clipboard (after/before) | `config/keymaps.lua` |
| Normal / Visual | `<C-d>` | Scroll down, cursor centered | `config/keymaps.lua` |
| Normal / Visual | `<C-g>` | Scroll up, cursor centered | `config/keymaps.lua` |
| Normal / Visual | `//` | Toggle comment | `plugins/comments.lua` |
| Normal / Visual | `<leader>/` | Toggle comment | `plugins/comments.lua` |

## File explorer (neo-tree)

| Key | Action |
| --- | --- |
| `<leader>e` | Toggle explorer |
| `<leader>o` | Focus explorer |

## Yazi

| Mode | Key | Action |
| --- | --- | --- |
| Normal / Visual | `<leader>-` | Open Yazi at current file |
| Normal | `<leader>yw` | Open Yazi in working directory |
| Normal | `<leader>yt` | Resume last Yazi session |

Inside Yazi: `<F1>` help, `<C-v>` vertical split, `<C-x>` horizontal split,
`<C-t>` new tab, `<C-s>` grep, `<C-\>` change working directory.

## Telescope

| Key | Action |
| --- | --- |
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fw` | Grep word under cursor |
| `<leader>fb` | Buffers |
| `<leader>fr` | Recent files (oldfiles) |
| `<leader>fh` | Help tags |
| `<leader>fd` | Diagnostics |
| `<leader>fk` | Keymaps |
| `<leader>fs` | LSP document symbols |
| `<leader>fc` | Fuzzy find in current buffer |
| `<leader>/` | Fuzzy find in current buffer |
| `<leader>fn` | Neovim config files |

Inside pickers: `<C-j>`/`<C-k>` move selection, `<C-q>` send to quickfix and
open it, `<Esc>` close. In the buffer picker `<C-d>` deletes the buffer.

## Buffers

| Key | Action |
| --- | --- |
| `<leader>bp` | Pin buffer |
| `<leader>bo` | Close other buffers |

## Run code

| Key | Action |
| --- | --- |
| `<F6>` | Save and run current file |
| `<leader>rr` | Save and run current file |
| `<leader>rf` | Run file |
| `<leader>rc` | Close runner |

## Git (gitsigns)

| Key | Action |
| --- | --- |
| `]c` / `[c` | Next / previous change |
| `<leader>hp` | Preview change (hunk) |
| `<leader>hs` | Stage change |
| `<leader>hr` | Reset change |
| `<leader>hb` | Blame line (full) |
| `<leader>ht` | Toggle current line blame |
| `<leader>hd` | Diff this file |

## LSP

Set when a language server attaches:

| Key | Action |
| --- | --- |
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `K` | Hover documentation |
| `<leader>rn` | Rename symbol |
| `<leader>ca` | Code action |
| `<leader>cf` | Format buffer |
| `[d` / `]d` | Previous / next diagnostic |
| `<leader>cd` | Show line diagnostics |

## Mason

| Key | Action |
| --- | --- |
| `<leader>m` | Open Mason |

## Diagnostics (trouble.nvim)

| Key | Action |
| --- | --- |
| `<leader>xx` | Toggle all diagnostics |
| `<leader>xb` | Toggle buffer diagnostics |
| `<leader>cd` | Show error float (also mapped by LSP) |

## Debugging (DAP)

| Key | Action |
| --- | --- |
| `F5` / `F8` | Start / continue |
| `F9` | Toggle breakpoint |
| `F7` | Step into |
| `F10` | Step over |
| `F12` | Step out |
| `S-F5` | Stop |
| `<leader>db` | Toggle breakpoint |
| `<leader>dB` | Conditional breakpoint |
| `<leader>dL` | Logpoint |
| `<leader>dc` | Continue |
| `<leader>dC` | Run to cursor |
| `<leader>dr` | Toggle debug console (REPL) |
| `<leader>dl` | Run last |
| `<leader>dR` | Restart |
| `<leader>dx` | Stop (terminate) |
| `<leader>dX` | Clear all breakpoints |
| `<leader>du` | Toggle debug panel |
| `<leader>de` | Evaluate expression (normal/visual) |
| `<leader>dw` | Add word under cursor to watch |

## Jupyter cells

Buffer-local, active in `.ipynb` files and Python buffers containing `# %%`
cell markers:

| Key | Action |
| --- | --- |
| `F6` | Run current cell |
| `F7` | Run current cell and go to next |
| `F8` | Run all cells |
| `F9` | New code cell |
| `<C-s>` | Save notebook |
| `<leader>jo` | Open cell output |
| `<leader>jd` | Delete cell output |
| `<leader>ji` | Interrupt kernel |
| `<leader>jr` | Restart kernel |
| `]c` / `[c` | Next / previous cell marker |

## Markdown

| Key | Action |
| --- | --- |
| `<leader>mr` | Toggle in-buffer markdown rendering |
| `<leader>mp` | Toggle browser preview |
| `<leader>mx` | Toggle checkbox |
| `j` / `k` | Move by screen line on wrapped text |

## Completion (blink.cmp)

| Key | Action |
| --- | --- |
| `<CR>` | Accept completion |
| `<Tab>` / `<S-Tab>` | Select next / previous item |
