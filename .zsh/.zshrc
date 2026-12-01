# ---------- PATH ----------
export PATH="/opt/nvim-linux-x86_64/bin:$PATH"

# ---------- History ----------
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS SHARE_HISTORY

# ---------- Completion (cached) ----------
autoload -Uz compinit
if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi
zstyle ':completion:*' menu select

# ---------- Cache slow init output ----------
_cache_init() {
  local name=$1; shift
  local file=~/.cache/zsh/$name.zsh
  mkdir -p ~/.cache/zsh
  if [[ ! -s $file || $(command -v "$1") -nt $file ]]; then
    "$@" > "$file" 2>/dev/null
  fi
  source "$file"
}

command -v fzf      >/dev/null && _cache_init fzf fzf --zsh
command -v zoxide   >/dev/null && _cache_init zoxide zoxide init zsh
command -v starship >/dev/null && _cache_init starship starship init zsh --print-full-init

# ---------- eza ----------
if command -v eza >/dev/null; then
  alias ls='eza --group-directories-first'
  alias ll='eza -lah --group-directories-first'
fi

# ---------- Plugins ----------
if [ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
  ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
  ZSH_AUTOSUGGEST_USE_ASYNC=1
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# syntax highlighting must be last
[ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && \
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh 



