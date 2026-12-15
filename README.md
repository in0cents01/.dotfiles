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

## Preview

![Neovim and tmux preview](./assets/2.png)

![Neovim and tmux gray theme preview](./assets/dotfiles_gray.png)

![Neovim and tmux full preview](./assets/dotfiles-preview.png)

## Requirements

| Tool | Purpose |
| :-- | :-- |
| `Neovim 0.12.5` | Editor |
| `git` | Clone repo, plugin installation |
| `build-essential` `curl` `unzip` | Treesitter parsers and Mason downloads |
| `ripgrep` `fd-find` `fzf` | Fuzzy search |
| `lazygit` | Git UI inside LazyVim |
| `nodejs` `npm` | Needed by many Mason language servers |
| `zsh` `tmux` `kitty` `starship` | Shell, multiplexer, terminal, prompt |
| Nerd Font | Icons (uses **Iosevka Nerd Font Mono**) |

> On Debian/Ubuntu, `fd-find` installs the binary as `fdfind`. Create the `fd` alias:
>
> ```sh
> mkdir -p ~/.local/bin
> ln -s "$(which fdfind)" ~/.local/bin/fd
> ```

## Installation

### 1. Install Neovim 0.12.5 (Linux x86_64)

```sh
curl -LO https://github.com/neovim/neovim/releases/download/v0.12.5/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
echo 'export PATH="$PATH:/opt/nvim-linux-x86_64/bin"' >> ~/.zshrc
```

Restart your shell, then check with `nvim --version`.

### 2. Install a Nerd Font

```sh
mkdir -p ~/.local/share/fonts/IosevkaNerdFont
(
  cd /tmp &&
  wget https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Iosevka.zip &&
  unzip -o Iosevka.zip -d ~/.local/share/fonts/IosevkaNerdFont
)
fc-cache -fv
fc-list | grep -i "Iosevka Nerd"
```

Then set your terminal to use **Iosevka Nerd Font Mono** (for kitty: `font_family Iosevka Nerd Font Mono` in `kitty.conf`).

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

### 5. Link the configs

Adjust the paths on the left if your folders are named differently.

```sh
ln -s ~/.dotfiles/nvim   ~/.config/nvim
ln -s ~/.dotfiles/kitty  ~/.config/kitty
ln -s ~/.dotfiles/tmux   ~/.config/tmux
ln -s ~/.dotfiles/zsh/.zshrc ~/.zshrc
ln -s ~/.dotfiles/starship/starship.toml ~/.config/starship.toml
```

### 6. First launch

```sh
nvim
```

Wait for `lazy.nvim` to install all plugins, restart Neovim, then run `:Mason` to check that language servers installed, and `:checkhealth` if anything looks wrong.

## Keybindings

| Key | Action |
| :-- | :-- |
| `jj` | Exit insert mode (Esc) |
| `F6` | Run current file |

## Credits

Built on [LazyVim](https://github.com/LazyVim/LazyVim). Thanks everyone!
