# tmux

Config: [`.tmux/tmux.conf`](../.tmux/tmux.conf) → `~/.tmux.conf`

## Core settings

| Setting | Value |
| --- | --- |
| Default shell | `/usr/bin/zsh` |
| Terminal | `tmux-256color`, truecolor (`terminal-features ",*:RGB"`) |
| Mouse | On |
| Base index | 1 for windows and panes |
| Renumber windows | On |
| Escape time | 10 ms |
| Focus events | On |

## Status bar

- Positioned at the **top**, centered (`status-justify absolute-centre`),
  refresh interval 5s.
- Style: background `#101010`, foreground `#d0d0d0`.
- Left: `[session]`.
- Windows: `#I:#W`; the current window is green `#a3b566`.
- Right: current pane path with `$HOME` replaced by `~` and middle directories
  shortened, then time, day-month-year.

## Panes and messages

- ASCII/simple borders (`pane-border-lines simple`).
- Inactive border `#666666`, active border `#1aa7ec`, pane background
  `#101010`.
- Message style: background `#101010`, foreground `#a3b566`.

## Plugins (TPM)

Plugins are declared at the end of the config and loaded by
`~/.tmux/plugins/tpm/tpm`:

| Plugin | Purpose |
| --- | --- |
| `tmux-plugins/tpm` | Plugin manager |
| `tmux-plugins/tmux-resurrect` | Save/restore sessions (`prefix + Ctrl-s` / `prefix + Ctrl-r` by default) |
| `tmux-plugins/tmux-continuum` | Automatic save and restore |
| `tmux-plugins/tmux-yank` | Copy to system clipboard |
| `christoomey/vim-tmux-navigator` | Move between tmux panes and Neovim splits with `Ctrl-h/j/k/l` |

### First-time setup

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux source-file ~/.tmux.conf
```

Inside tmux press `prefix + I` (default prefix `Ctrl-b`) to install the
plugins. The `run '~/.tmux/plugins/tpm/tpm'` line must stay last in the config.
