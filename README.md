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

![Neovim and tmux preview](/assets/main.png)


## Jupyter for neovim
![jupyter in neovim](/assets/github.gif)

## Installation

### 1. Install Neovim 0.12.5 (Linux x86_64)

```sh
curl -LO https://github.com/neovim/neovim/releases/download/v0.12.5/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
echo 'export PATH="$PATH:/opt/nvim-linux-x86_64/bin"' >> ~/.zshrc
```

### 2. Install a Nerd Font

```sh
mkdir -p ~/.local/share/fonts/IosevkaNerdFont(
cd /tmp &&
wget https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Iosevka.zip &&
unzip -o Iosevka.zip -d ~/.local/share/fonts/IosevkaNerdFont)
fc-cache -fv
fc-list | grep -i "Iosevka Nerd"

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

From the terminal (headless, plugins only — no Mason tools):

```sh
nvim --headless "+Lazy! install" +qa
```

## Credits

Built on [LazyVim](https://github.com/LazyVim/LazyVim). Thanks everyone!
