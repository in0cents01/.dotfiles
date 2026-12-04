
# ---------- PATH ----------
export PATH="/opt/nvim-linux-x86_64/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

# ---------- Editor / locale ----------
export EDITOR=nvim
export VISUAL=nvim
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
export COLORTERM=truecolor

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
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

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

# ---------- fzf (with icons in previews) ----------
if command -v fzf >/dev/null; then
  if command -v fd >/dev/null; then
    export FZF_DEFAULT_COMMAND='fd --hidden --strip-cwd-prefix --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --strip-cwd-prefix --exclude .git'
  fi
  export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border rounded'
  if command -v eza >/dev/null; then
    export FZF_ALT_C_OPTS="--preview 'eza --tree --icons --color=always --level=2 {} | head -200'"
  fi
  _cache_init fzf fzf --zsh
fi

command -v zoxide   >/dev/null && _cache_init zoxide zoxide init zsh
command -v starship >/dev/null && _cache_init starship starship init zsh --print-full-init

# ---------- eza (icons everywhere) ----------
if command -v eza >/dev/null; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -lah --icons --group-directories-first'
  alias la='eza -a --icons --group-directories-first'
  alias lt='eza --tree --level=2 --icons --group-directories-first'
  alias lta='eza --tree --level=2 -a --icons --group-directories-first --ignore-glob=".git"'
fi

# ---------- Aliases ----------
alias v='nvim'
alias vi='nvim'
alias vim='nvim'
alias ..='cd ..'
alias ...='cd ../..'
alias grep='grep --color=auto'
command -v bat >/dev/null && alias cat='bat --paging=never'
command -v batcat >/dev/null && alias cat='batcat --paging=never'

# ---------- Plugins ----------
if [ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
  ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
  ZSH_AUTOSUGGEST_USE_ASYNC=1
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# syntax highlighting must be last
[ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && \
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
