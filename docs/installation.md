# Installation

Everything needed to use these dotfiles on a Linux machine. For the short
version see the [README](../README.md).

## 1. Prerequisites

### Required

| Tool | Why |
| --- | --- |
| `git`, `curl`, `unzip` | Cloning the repo and installing tools |
| [Neovim 0.12.5](https://github.com/neovim/neovim/releases) | The Neovim config targets this version |
| A Nerd Font | Icons in Neovim, the shell and the prompt |

### Optional (detected at runtime, extra behaviour when present)

| Tool | Used by |
| --- | --- |
| `zsh`, `fish` | The two shells configured in this repo |
| `tmux` | Terminal multiplexer config |
| `kitty`, `alacritty` | Terminal emulators |
| `starship` | Shell prompt |
| `fzf`, `fd`, `ripgrep` | Zsh fzf integration; Telescope live grep |
| `zoxide` | Smarter `cd` (Zsh) |
| `eza` | Zsh `ls`/`ll`/`la`/`lt`/`lta` aliases and fzf previews |
| `vivid` | Generates `LS_COLORS` (`gruvbox-dark-hard`); a fallback palette is built in |
| `bat` | `cat` alias and man-pager fallback |
| `yazi` | File manager (Neovim plugin and Fish `y` wrapper) |
| `chafa` | Renders the Neovim dashboard logo |
| `make` + C compiler | Builds `telescope-fzf-native` |
| Python `venv` | Jupyter kernel setup (see below) |

## 2. Install Neovim 0.12.5 (Linux x86_64)

```sh
curl -LO https://github.com/neovim/neovim/releases/download/v0.12.5/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
echo 'export PATH="$PATH:/opt/nvim-linux-x86_64/bin"' >> ~/.zshrc
```

The Zsh config already prepends `/opt/nvim-linux-x86_64/bin` to `PATH`.

## 3. Install a Nerd Font

The terminal configs use **Maple Mono**. Any Nerd Font works, as long as the
terminal font family matches (or you update `kitty/kitty.conf` and
`alacritty/alacritty.toml`).

```sh
mkdir -p ~/.local/share/fonts/MapleMono
# download Maple Mono NF (or another Nerd Font) and unzip into that folder
fc-cache -fv
fc-list | grep -i "Maple Mono"
```

## 4. Clone the repository

```sh
git clone https://github.com/in0cents01/.dotfiles.git ~/.dotfiles
```

## 5. Back up existing configs

```sh
mv ~/.config/nvim      ~/.config/nvim.bak      2>/dev/null
mv ~/.local/share/nvim ~/.local/share/nvim.bak 2>/dev/null
mv ~/.local/state/nvim ~/.local/state/nvim.bak 2>/dev/null
mv ~/.cache/nvim       ~/.cache/nvim.bak       2>/dev/null
```

Do the same for any other config you are about to replace (`kitty`,
`alacritty`, `fish`, `.zshrc`, `.tmux.conf`, `.gitconfig`).

## 6. Link (or copy) the configs

Symlinking is recommended: edits in `~/.config` then show up in the repo.
Create parent directories first if they do not exist
(`mkdir -p ~/.config/kitty ~/.config/alacritty ~/.config/Code/User`).

```sh
ln -s ~/.dotfiles/nvim                ~/.config/nvim
ln -s ~/.dotfiles/kitty               ~/.config/kitty
ln -s ~/.dotfiles/alacritty           ~/.config/alacritty
ln -s ~/.dotfiles/fish                ~/.config/fish
ln -s ~/.dotfiles/.zsh/.zshrc         ~/.zshrc
ln -s ~/.dotfiles/.zsh/starship.toml  ~/.config/starship.toml
ln -s ~/.dotfiles/.tmux/tmux.conf     ~/.tmux.conf
ln -s ~/.dotfiles/git/.gitconfig      ~/.gitconfig
# optional
ln -s ~/.dotfiles/.vscode/settings.json ~/.config/Code/User/settings.json
```

If you prefer copies, copy the same source files to the same target paths.

The Fish shell also ships two helper functions (see [Shell](shell.md)):
`ln-swap` and `dot` — `dot nvim` moves `~/.config/nvim` into
`~/.dotfiles/nvim` and leaves a symlink behind (the repo path must not exist
yet, so this is for adopting an existing local config, not for installing
from an already-cloned repo).

## 7. First launch of Neovim

```sh
nvim
```

`lazy.nvim` bootstraps itself, installs LazyVim and every plugin, and Mason
installs the configured LSP servers and tools. Wait for the installs to
finish, then restart Neovim.

Plugin management:

```vim
:Lazy install    " install missing plugins only
:Lazy sync       " install missing + update + clean unused
:Lazy restore    " pin versions to lazy-lock.json
:Lazy clean      " remove disabled/unused plugins
```

## 8. Jupyter / Python setup (optional)

The Jupyter config ([`nvim/lua/plugins/jubpyter.lua`](../nvim/lua/plugins/jubpyter.lua))
looks for a dedicated Python environment at `~/.venvs/nvim`. If
`~/.venvs/nvim/bin/python` exists it is used as the Neovim Python host and
prepended to `PATH` so `jupytext` is found.

```sh
python3 -m venv ~/.venvs/nvim
~/.venvs/nvim/bin/pip install pynvim jupytext jupyter_client ipykernel
```

## 9. tmux plugins (TPM)

The tmux config loads TPM from `~/.tmux/plugins/tpm`:

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux source-file ~/.tmux.conf
```

Inside tmux press `prefix + I` (default prefix `Ctrl-b`) to install the
plugins listed in [tmux](tmux.md).

## 10. Dashboard logo (optional)

The Neovim dashboard renders `nvim/logo.jpeg` with `chafa`. Without `chafa`
the dashboard still opens, just without the logo image.
