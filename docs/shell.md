# Shell

Two shells are configured: **Zsh** (interactive default in tmux) and **Fish**.

## Zsh

Config: [`.zsh/.zshrc`](../.zsh/.zshrc) → `~/.zshrc`

### Path and environment

```sh
export PATH="/opt/nvim-linux-x86_64/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export EDITOR=nvim VISUAL=nvim
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 COLORTERM=truecolor
```

### History

- `HISTSIZE` / `SAVEHIST` = 50000, history in `~/.zsh_history`.
- `HIST_IGNORE_ALL_DUPS`, `SHARE_HISTORY`.

### Colors

- Uses `vivid generate gruvbox-dark-hard` for `LS_COLORS` when `vivid` is
  installed; otherwise falls back to a built-in 256-color palette covering
  directories, common code files, media, archives and documents.

### Completion

- `compinit` result is cached in `~/.zcompdump` for 24 hours
  (`compinit -C` when the dump is fresh).
- Menu select and LS_COLORS-aware completion list colors.

### Cached init (`_cache_init`)

Slow shell integrations are generated into `~/.cache/zsh/<name>.zsh` and
re-generated only when the binary changes (newer than the cache file):

```sh
_cache_init fzf      fzf --zsh
_cache_init zoxide   zoxide init zsh
_cache_init starship starship init zsh --print-full-init
```

### fzf

- `FZF_DEFAULT_COMMAND` and `FZF_CTRL_T_COMMAND` use `fd --hidden
  --strip-cwd-prefix --exclude .git`; `FZF_ALT_C_COMMAND` lists directories.
- Gruvbox colors, 40% height, reverse layout, rounded border.
- `Alt-C` preview runs `eza --tree --icons --level=2` when `eza` exists.

### Aliases

| Alias | Command |
| --- | --- |
| `ls` | `eza --color=always --icons=always --group-directories-first` |
| `ll` | `eza -lah --icons --group-directories-first` |
| `la` | `eza -a --icons --group-directories-first` |
| `lt` | `eza --tree --level=2 --icons --group-directories-first` |
| `lta` | `lt` including dotfiles, ignoring `.git` |
| `v`, `vi`, `vim` | `nvim` |
| `..`, `...` | `cd ..`, `cd ../..` |
| `grep` | `grep --color=auto` |
| `cat` | `bat --paging=never` (or `batcat` if that is the binary name) |

### Plugins

Loaded from system paths when present:

- `/usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh` — async suggestions,
  max buffer size 20.
- `/usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh` — sourced
  last.

### Prompt

Starship is initialized in Zsh only.

Config: [`.zsh/starship.toml`](../.zsh/starship.toml) → `~/.config/starship.toml`

Prompt order: `directory` → `git_branch` → `git_state` → `git_metrics` →
`git_status` → `python` → `cmd_duration` → `character`.

| Segment | Details |
| --- | --- |
| Directory | Warm gold `#f5c98a`, full path (`truncate_to_repo = false`) |
| Git branch | Purple `#a38bd4` |
| Git state | Yellow `#e5c07b` (rebase/merge progress) |
| Git metrics | `+added` green `#98c379`, `-deleted` red `#e06c75` |
| Git status | Symbols: `=` conflicted, `⇡` ahead, `⇣` behind, `⇕` diverged, `?` untracked, `$` stashed, `!` modified, `+` staged, `»` renamed, `✘` deleted |
| Python | Virtualenv name in blue `#7aa2c9` (detection disabled; shows only when a venv is active) |
| Command duration | Shown after 1s, teal `#85c1b8` |
| Character | `λ` — `#d0d0d0` on success, `#e06c75` on error |

## Fish

Config: [`fish/config.fish`](../fish/config.fish) → `~/.config/fish/config.fish`

### Environment

- `EDITOR=nvim`
- `HELIX_RUNTIME=~/git/helix/runtime`

### Interactive setup

- Sources `$__fish_config_dir/aliases.fish` and
  `$__fish_config_dir/system.fish` if they exist (local, not in this repo).
- Loads `opam env` when `opam` is installed.
- Adds `cht.sh` completion via `curl -s cht.sh/:list`.
- `MANPAGER`: `nvim +Man!` when Neovim exists, otherwise `bat -plman`.
- When `yazi` is installed, defines the `y` wrapper that changes the shell's
  working directory to the directory yazi exits in (`--cwd-file`), and aliases
  `f=y`.

### Functions

| Function | Description |
| --- | --- |
| `ln-swap from to` | Aborts if `to` exists; otherwise moves `from` to `to` and replaces `from` with a symlink to `to` |
| `dot <name>` | `ln-swap ~/.config/<name> ~/.dotfiles/<name>` — moves a local `~/.config` directory into the dotfiles repo and symlinks it back. The repo path must not already exist (so it is for adopting a config, not installing from an already-populated repo) |

### Key bindings

| Key | Action |
| --- | --- |
| `Ctrl-z` | `fg` (reopen suspended job) and repaint the command line |
| `Alt-v` | Paste from clipboard (`fish_clipboard_paste`) |
| `Ctrl-h` | Backward delete char |
| `Super-Backspace` | Backward kill word |
| `Ctrl-x` | Edit command line in `$EDITOR` |
| `Alt-z` | Undo |
| `Alt-Shift-z` | Redo |
| `Alt-e` | Inside Zellij: `cd` from the Zellij file picker |
