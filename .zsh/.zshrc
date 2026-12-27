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

# ---------- Colors (this is what colors the icons) ----------
if command -v vivid >/dev/null; then
  export LS_COLORS="$(vivid generate gruvbox-dark-hard)"
else
  export LS_COLORS="di=1;38;5;109:ln=38;5;108:so=38;5;175:pi=38;5;214:ex=1;38;5;142:bd=38;5;214:cd=38;5;214:su=1;38;5;167:sg=1;38;5;167:tw=1;38;5;109:ow=1;38;5;109:\
*.md=38;5;214:*.txt=38;5;223:*.json=38;5;214:*.yml=38;5;214:*.yaml=38;5;214:*.toml=38;5;214:\
*.c=38;5;109:*.h=38;5;109:*.cpp=38;5;109:*.rs=38;5;208:*.go=38;5;109:*.py=38;5;214:*.js=38;5;220:*.ts=38;5;109:*.lua=38;5;109:*.sh=38;5;142:*.zsh=38;5;142:*.java=38;5;167:*.sql=38;5;175:\
*.html=38;5;208:*.css=38;5;109:*.scss=38;5;175:\
*.png=38;5;175:*.jpg=38;5;175:*.jpeg=38;5;175:*.gif=38;5;175:*.svg=38;5;175:*.webp=38;5;175:\
*.mp3=38;5;108:*.mp4=38;5;108:*.mkv=38;5;108:*.wav=38;5;108:\
*.zip=38;5;167:*.tar=38;5;167:*.gz=38;5;167:*.xz=38;5;167:*.7z=38;5;167:*.deb=38;5;167:\
*.pdf=38;5;167:*.docx=38;5;109:*.xlsx=38;5;142:*.log=38;5;245:*.lock=38;5;245"
fi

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
  export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border rounded --ansi
    --color=bg+:#3c3836,bg:#282828,spinner:#fb4934,hl:#928374
    --color=fg:#ebdbb2,header:#928374,info:#8ec07c,pointer:#fb4934
    --color=marker:#fb4934,fg+:#ebdbb2,prompt:#fb4934,hl+:#fb4934'
  if command -v eza >/dev/null; then
    export FZF_ALT_C_OPTS="--preview 'eza --tree --icons --color=always --level=2 {} | head -200'"
  fi
  _cache_init fzf fzf --zsh
fi

command -v zoxide   >/dev/null && _cache_init zoxide zoxide init zsh
command -v starship >/dev/null && _cache_init starship starship init zsh --print-full-init

# ---------- eza (colored icons everywhere) ----------
if command -v eza >/dev/null; then
  alias ls='eza --color=always --icons=always --group-directories-first'
  alias ll='eza -lah --color=always --icons=always --group-directories-first'
  alias la='eza -a --color=always --icons=always --group-directories-first'
  alias lt='eza --tree --level=2 --color=always --icons=always --group-directories-first'
  alias lta='eza --tree --level=2 -a --color=always --icons=always --group-directories-first --ignore-glob=".git"'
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































