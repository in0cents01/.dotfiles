<div align="center">

# .dotfiles

![Neovim](https://img.shields.io/badge/Neovim-0.12.5-57A143?style=for-the-badge&logo=neovim&logoColor=white)
![LazyVim](https://img.shields.io/badge/Distro-LazyVim-0A7AFF?style=for-the-badge)
![Lua](https://img.shields.io/badge/Made%20with-Lua-2C2D72?style=for-the-badge&logo=lua&logoColor=white)
![Kitty](https://img.shields.io/badge/Terminal-Kitty-FFB86C?style=for-the-badge)
![tmux](https://img.shields.io/badge/tmux-1BB91F?style=for-the-badge&logo=tmux&logoColor=white)
![Zsh](https://img.shields.io/badge/Shell-Zsh-F15A24?style=for-the-badge&logo=gnubash&logoColor=white)
![Starship](https://img.shields.io/badge/Prompt-Starship-DD0B78?style=for-the-badge&logo=starship&logoColor=white)

</div>

---

Personal configuration files for a Linux workstation: **Neovim** (LazyVim),
**Zsh** + **Fish**, **tmux**, **kitty**, **alacritty**, **Starship**, **Git**
and **VS Code**.

## Highlights

- **Neovim** — LazyVim on lazy.nvim, Telescope, neo-tree, yazi, blink.cmp,
  treesitter, Mason + LSP, error-lens diagnostics, gitsigns, nvim-dap
  debugging (VS Code style), VS Code-style Jupyter notebooks with molten-nvim,
  rendered Markdown + browser preview, many colorschemes with a global
  no-italic policy.
- **Shell** — Zsh with cached fzf/zoxide/starship init, eza/bat aliases and a
  gruvbox `LS_COLORS`; Fish with a yazi `y` wrapper and dotfile helper
  functions; Starship prompt.
- **Terminal** — kitty and alacritty share the same minimal flat look
  (Maple Mono, dark `#101010`, block cursor, no decorations).
- **tmux** — zsh shell, top status bar, simple pane borders, TPM with
  resurrect / continuum / yank / vim-tmux-navigator.
- **Git** — rebase-on-pull, auto-stash, rerere, zdiff3 conflicts and aliases.

## Repository structure

| Path | Target | Description |
| --- | --- | --- |
| `nvim/` | `~/.config/nvim/` | Neovim / LazyVim configuration |
| `kitty/kitty.conf` | `~/.config/kitty/kitty.conf` | Kitty terminal |
| `alacritty/alacritty.toml` | `~/.config/alacritty/alacritty.toml` | Alacritty terminal |
| `fish/config.fish` | `~/.config/fish/config.fish` | Fish shell |
| `.zsh/.zshrc` | `~/.zshrc` | Zsh shell |
| `.zsh/starship.toml` | `~/.config/starship.toml` | Starship prompt |
| `.tmux/tmux.conf` | `~/.tmux.conf` | tmux multiplexer |
| `git/.gitconfig` | `~/.gitconfig` | Git configuration |
| `.vscode/settings.json` | `~/.config/Code/User/settings.json` | VS Code user settings |
| `assets/` | — | Screenshots and GIFs |

## Documentation

| Document | Contents |
| --- | --- |
| [docs/installation.md](docs/installation.md) | Prerequisites, cloning, linking configs, first launch, Jupyter venv, tmux plugins |
| [docs/neovim.md](docs/neovim.md) | Neovim layout, plugin inventory, LSP/Mason, Jupyter, debugging, markdown, themes |
| [docs/keymaps.md](docs/keymaps.md) | Full Neovim keybinding cheat sheet |
| [docs/shell.md](docs/shell.md) | Zsh, Fish, aliases, functions, Starship |
| [docs/terminal.md](docs/terminal.md) | Kitty and Alacritty |
| [docs/tmux.md](docs/tmux.md) | tmux settings and plugins |
| [docs/git.md](docs/git.md) | Git behaviour and aliases |
| [docs/vscode.md](docs/vscode.md) | VS Code settings |

## Preview

![Neovim and tmux preview](/assets/dotpreview.png)


## Jupyter Neovim


![jupyter in neovim](/assets/screencast_hq.gif)


## Markdown Neovim


![Markdown neovim](/assets/video.gif)

## Cursor 

 ![Cursor](/assets/screencast_13s.gif)


## Installation

> Quick start for Neovim below. Full setup for every component (fonts,
> terminals, tmux, Jupyter) is in [docs/installation.md](docs/installation.md).

### 1. Install Neovim 0.12.5 (Linux x86_64)

```sh
curl -LO https://github.com/neovim/neovim/releases/download/v0.12.5/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
echo 'export PATH="$PATH:/opt/nvim-linux-x86_64/bin"' >> ~/.zshrc
```

### 2. Install a Nerd Font

The terminal configs use **Maple Mono**. Any Nerd Font works as long as you
set its name in `kitty/kitty.conf` and `alacritty/alacritty.toml`.

```sh
mkdir -p ~/.local/share/fonts/MapleMono
# download Maple Mono NF and unzip into that folder
fc-cache -fv
fc-list | grep -i "Maple Mono"
```

### 3. Clone the repository

```sh
git clone https://github.com/in0cents01/.dotfiles.git ~/.dotfiles
```

### 4. Back up existing configs

```sh
mv ~/.config/nvim      ~/.config/nvim.bak      2>/dev/null
mv ~/.local/share/nvim ~/.local/share/nvim.bak 2>/dev/null
mv ~/.local/state/nvim ~/.local/state/nvim.bak 2>/dev/null
mv ~/.cache/nvim       ~/.cache/nvim.bak       2>/dev/null
```


### 5. First launch

```sh
nvim
```

### 6. Manage Neovim plugins

Plugins are managed by lazy.nvim and installed automatically on first launch. To manage them manually:

```vim
:Lazy install    " install missing plugins only
:Lazy sync       " install missing + update + clean unused
:Lazy restore    " pin versions to lazy-lock.json
:Lazy clean      " remove disabled/unused plugins
```


## Credits

Built on [LazyVim](https://github.com/LazyVim/LazyVim). Thanks everyone!
