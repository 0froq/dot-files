#!/usr/bin/env zsh
# File Name: .zshrc
# Last Modified: 2026-06-10 22:27:07
# Line Count: 552
#
# Main Zsh Configuration

# =============================================================================
# 1. ENVIRONMENT VARIABLES & EXPORTS
# =============================================================================
# Global environment variables and PATH modifications
export EDITOR="nvim"
export VISUAL="nvim"
export NVMDIR="$HOME/.nvm"
export PNPM_HOME="$HOME/Library/pnpm"
export CORPUS_DIR="$HOME/2_areas/knowledge_management/blog/docs/corpus"
export ZOTERO_BIB_FILE="$HOME/3_resources/research/refs/zotero.bib"
export AIHUB_MIX_API_KEY="sk-19voXIXyGAZWDfRS0b0aAeA9692d4040A6B3Ec10F143B10b"
export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/ripgreprc"
export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"
export EZA_CONFIG_DIR="$HOME/.config/eza"
export OPENCODE_SERVER_PASSWORD="oQ939393"
# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
# LS_COLORS for eza (if needed, but eza has its own config)
export LS_COLORS=""
export LS_COLORS="di=1;97:fi=37:ln=37:*=37\
"

# export FZF_DEFAULT_OPTS='
# --preview "bat --color=always --style=plain {}" --preview-window "~3"\
# --preview-window "right,60%,border-left,+{2}+3/3,~3"\
# --color=fg:-1,fg+:#fff9f5,bg:-1,bg+:#272727\
# --color=hl:#60b89a,hl+:#9adcc0,info:#6f6d6c,marker:#6fa8f0\
# --color=prompt:#fff9f5,spinner:#b7b3b0,pointer:#fff9f5,header:#fff9f5\
# --color=border:#272727,preview-label:#68f4df,label:#826363,query:#fff9f5\
# --border="sharp" --border-label=""\
# --marker="*" --pointer="▌" --separator="─" --scrollbar="│"\
# --layout="reverse" --info="right"\
# --height=40%\
# --bind="alt-p:toggle-preview"\
# --tmux="top,100%,60%"\
# '

export FZF_DEFAULT_OPTS=''

export FZF_DEFAULT_OPTS_FILE=~/.config/fzf/.fzfrc

export FZF_ALT_C_OPTS="
  --walker-skip .git,node_modules,target,.sisyphus
  --preview 'tree -C {}'
  "

export PI_CODING_AGENT_DIR="~/.config/pi/agent"
export PI_CACHE_RETENTION="long"

# PATH modifications (order matters!)
PATH="$HOME/bin:$PATH"
PATH="$HOME/.cargo/bin:$PATH"
PATH="$HOME/.rvm/bin:$PATH"
PATH="$HOME/.juliaup/bin:$PATH"
PATH="$HOME/.local/bin:$PATH"
# PATH="/opt/homebrew/bin:$PATH"
PATH="/usr/local/lib:$PATH"
PATH="/usr/local/bin:$PATH"

# Dynamic PATH (pnpm)
case "$PATH" in
  *"$PNPM_HOME"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# =============================================================================
# 2. ZIM FRAMEWORK INITIALIZATION
# =============================================================================
# Zim: Fast, modular Zsh configuration framework
ZIM_HOME="${ZDOTDIR:-$HOME}/.zim"

# Download zimfw.zsh bootstrap (if missing)
if [[ ! -e ${ZIM_HOME}/zimfw.zsh ]]; then
  # if command -v curl >/dev/null; then
  # if (( ${+commands[curl]} )); then
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --create-dirs -o "${ZIM_HOME}/zimfw.zsh" \
      "https://github.com/zimfw/zimfw/releases/latest/download/zimfw.zsh"
  else
    mkdir -p "${ZIM_HOME}" && wget -nv -O "${ZIM_HOME}/zimfw.zsh" \
      "https://github.com/zimfw/zimfw/releases/latest/download/zimfw.zsh"
  fi
fi

# Install missing modules, or when ~/.zimrc changes
if [[ ! "${ZIM_HOME}/init.zsh" -nt "${ZDOTDIR:-$HOME}/.zimrc" ]]; then
  source "${ZIM_HOME}/zimfw.zsh" init -q
fi

# Initialize modules from ~/.zimrc
source "${ZIM_HOME}/init.zsh"

unsetopt autocd

# =============================================================================
# 3. HISTORY CONFIGURATION
# =============================================================================
# History settings: file, size, deduplication
HISTFILE="$HOME/.zsh_history"
HISTSIZE=999
SAVEHIST=1000
setopt SHARE_HISTORY          # Session history shared across terminals
setopt HIST_EXPIRE_DUPS_FIRST # Expire duplicates first
setopt HIST_IGNORE_DUPS       # Ignore consecutive duplicates
setopt HIST_VERIFY            # Show expanded command before execution
setopt HIST_IGNORE_ALL_DUPS   # Remove older duplicates during addition

# =============================================================================
# 4. ZLE & KEYBINDINGS CONFIGURATION
# =============================================================================
# Keymap indicators for Vi mode
function zle-keymap-select {
  case $KEYMAP in
    vicmd)
      echo -ne '\e[1 q'
      ;;
    viins|main)
      echo -ne '\e[5 q'
      ;;
  esac
}

function zle-line-init {
  echo -ne '\e[5 q'
}

zle -N zle-keymap-select
zle -N zle-line-init

# ZLE: Zsh Line Editor
bindkey -e

# Command line editing with nvim
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

bindkey '^U' undefined-key
bindkey -r '^U'

# =============================================================================
# 5. COMPLETION & PROMPT
# =============================================================================
# Completion (handled by Zim, but can override here)
zstyle ':completion:*' menu select

# bun completions
[ -s "/Users/oQ/.bun/_bun" ] && source "/Users/oQ/.bun/_bun"

# Prompt: Starship
eval "$(starship init zsh)"

# FZF: Fuzzy finder (if installed)
source <(fzf --zsh)

# Custom fzf-based file search with preview
w() {
  #!/usr/bin/env bash

  RG_PREFIX="rg --column --line-number --no-heading --color=always --smart-case "
  INITIAL_QUERY="${*:-}"
  fzf --ansi --disabled --query "$INITIAL_QUERY" \
    --bind "start:reload:$RG_PREFIX {q} || true" \
    --bind "change:reload:sleep 0.1; $RG_PREFIX {q} || true" \
    --delimiter : \
    --preview 'bat --color=always --style=plain {1} --highlight-line {2}' \
    --bind 'enter:become(nvim {1} +{2})'
}

# =============================================================================
# 6. TOOLS & PACKAGE MANAGERS INITIALIZATION
# =============================================================================
# Hooks
autoload -Uz add-zsh-hook

# Update terminal title on directory change
chpwd_update_title() {
  print -Pn "\e]2;%~\a"
}
add-zsh-hook chpwd chpwd_update_title

# List directory contents after changing directory
chpwd_ls() {
  eza --color=always --no-time --no-user --long
}

add-zsh-hook chpwd chpwd_ls

rename_zellij_tab() {
    local dir_name=$(basename "$PWD")
    zellij action rename-tab "$dir_name" 2>/dev/null
}

rename_zellij_pane() {
    local dir_name=$(basename "$PWD")
    zellij action rename-pane "$dir_name" 2>/dev/null
}

precmd() {
  # If in Zellij
  # Run `zellij list-sessions` to check if any session is `current`
  if zellij list-sessions 2>/dev/null | grep -q 'current'; then
    rename_zellij_tab
    rename_zellij_pane
  fi
}

# Directory jumping
eval "$(zoxide init zsh)"

# Node Version Manager
[ -s "$NVMDIR/nvm.sh" ] && \. "$NVMDIR/nvm.sh"
[ -s "$NVMDIR/bash_completion" ] && \. "$NVMDIR/bash_completion"

# Command correction
eval "$(thefuck --alias)"

# Boot up x-cmd
[ ! -f "$HOME/.x-cmd.root/X" ] || . "$HOME/.x-cmd.root/X"

# Yazi
# function y() {
#   local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
#   command yazi "$@" --cwd-file="$tmp"
#   IFS= read -r -d '' cwd <"$tmp"
#   [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
#   rm -f -- "$tmp"
# }

# =============================================================================
# 7. ALIASES & FUNCTIONS
# =============================================================================
git-sub-changes() {
  local submodule=${1:-nvim}
  local old_sha new_sha summary changelog gh_url

  old_sha=$(git ls-tree HEAD~1 "$submodule" 2>/dev/null | awk '{print substr($3,2)}')
  new_sha=$(git rev-parse ":$submodule" 2>/dev/null)

  [[ -z "$old_sha" || -z "$new_sha" ]] && {
    echo "❌ SHA failed: $(git submodule status "$submodule")"
    return 1
  }
  [[ "$old_sha" == "$new_sha" ]] && {
    echo "ℹ️ No changes"
    return 0
  }

  echo "📊 $submodule: ${old_sha:0:7} → ${new_sha:0:7}"

  summary=$(git submodule summary "$submodule" 2>/dev/null | head -3 | sed 's/^/  /')
  changelog="  $(git show --oneline -1 "$new_sha" 2>/dev/null | head -1 | sed 's/^/  /')"

  gh_url=$(git config --file .gitmodules "submodule.$submodule.url" | head -1 |
    sed 's|git@github.com:|https://github.com/|g;s|\.git$||')/commit/$new_sha

  cat <<EOF

build: update $submodule to ${new_sha:0:7}

$summary$changelog

🔗 $gh_url
EOF

  echo -n "commit? (y/N): "
  read -r reply
  [[ "$reply" =~ ^[Yy] ]] && {
    git commit -m "build: update $submodule to ${new_sha:0:7}" \
      -m "$(git submodule summary "$submodule" 2>/dev/null | head -3)"
  }
}
alias gsc='git-sub-changes'

pcolor() {
  echo -en "\n   +  "
  for i in {0..35}; do
    printf "%2b " $i
  done
  printf "\n\n %3b  " 0
  for i in {0..15}; do
    echo -en "\033[48;5;${i}m  \033[m "
  done
  #for i in 16 52 88 124 160 196 232; do
  for i in {0..6}; do
    let "i = i*36 +16"
    printf "\n\n %3b  " $i
    for j in {0..35}; do
      let "val = i+j"
      echo -en "\033[48;5;${val}m  \033[m "
    done
  done
  echo -e "\n"
}

clipcopy_auto() {
  emulate -L zsh

  if (( ${+commands[pbcopy]} )); then
    pbcopy
  elif [[ -n "${WAYLAND_DISPLAY:-}" ]] && (( ${+commands[wl-copy]} )); then
    wl-copy
  elif [[ -n "${DISPLAY:-}" ]] && (( ${+commands[xclip]} )); then
    xclip -selection clipboard -in
  elif [[ -n "${DISPLAY:-}" ]] && (( ${+commands[xsel]} )); then
    xsel --clipboard --input
  elif (( ${+commands[clip.exe]} )); then
    clip.exe
  else
    print -u2 "clipboard backend not found: need pbcopy / wl-copy / xclip / xsel / clip.exe"
    return 1
  fi
}

gen_truecolor_256() {
  emulate -L zsh

  if (( $# < 4 || $# > 5 )); then
    print -u2 "usage: gen_truecolor_256 <min> <max> <high> ow> [ghostty]"
    print -u2 "example:"
    print -u2 "  gen_truecolor_256 15 250 4 1"
    print -u2 "  gen_truecolor_256 15 250 4 1 ghostty"
    return 1
  fi

  local min=$1
  local max=$2
  local high=$3
  local low=$4
  local mode="${5:-preview}"

  if (( min < 0 || min > 255 || max < 0 || max > 255 || min >= max )); then
    print -u2 "min/max must satisfy: 0 <= min < max <= 255"
    return 1
  fi

  if (( high < 0 || high > 5 || low < 0 || low > 5 )); then
    print -u2 "high/low must be in 0..5"
    return 1
  fi

  local -a level
  local i

  for i in {0..5}; do
    level[$((i+1))]=$(( min + ((max - min) * i + 2) / 5 ))
  done

  _tc_block() {
    printf '\033[48;2;%d;%d;%dm  \033[0m' "$1" "$2" "$3"
  }

  _tc_hex() {
    printf '#%02x%02x%02x' "$1" "$2" "$3"
  }

  _tc_rgb_by_index() {
    local idx=$1
    local gray
    local bright_high bright_low

    bright_high=$(( high < 4 ? high + 2 : 5 ))
    if (( low < high )); then
      bright_low=$(( low < 4 ? low + 1 : 5 ))
    else
      bright_low=$low
    fi

    case "$idx" in
      0)  printf '%d %d %d' $level[1] $level[1] $level[1] ;;
      
      1)  printf '%d %d %d' $level[6] $level[3] $level[3] ;;
      2)  printf '%d %d %d' $level[3] $level[5] $level[4] ;;
      3)  printf '%d %d %d' $level[6] $level[5] $level[3] ;;
      4)  printf '%d %d %d' $level[3] $level[4] $level[6] ;;
      5)  printf '%d %d %d' $level[5] $level[3] $level[4] ;;
      6)  printf '%d %d %d' $level[3] $level[5] $level[5] ;;
      
      7)  printf '%d %d %d' $level[4] $level[4] $level[4] ;;

      8)  printf '%d %d %d' $level[2] $level[2] $level[2] ;;

      9)  printf '%d %d %d' $level[6] $level[2] $level[2] ;;
      10) printf '%d %d %d' $level[2] $level[5] $level[3] ;;
      11) printf '%d %d %d' $level[6] $level[5] $level[2] ;;
      12) printf '%d %d %d' $level[2] $level[3] $level[6] ;;
      13) printf '%d %d %d' $level[6] $level[2] $level[4] ;;
      14) printf '%d %d %d' $level[3] $level[6] $level[6] ;;

      15) printf '%d %d %d' $level[6] $level[6] $level[6] ;;
      *)
        if (( idx >= 16 && idx <= 231 )); then
          local n=$(( idx - 16 ))
          local rr=$(( n / 36 ))
          local gg=$(( (n % 36) / 6 ))
          local bb=$(( n % 6 ))
          printf '%d %d %d' \
            $level[$((rr+1))] \
            $level[$((gg+1))] \
            $level[$((bb+1))]
        elif (( idx >= 232 && idx <= 255 )); then
          local k=$(( idx - 232 ))
          gray=$(( min + ((max - min) * k + 11) / 23 ))
          printf '%d %d %d' $gray $gray $gray
        else
          return 1
        fi
        ;;
    esac
  }

  _tc_emit_ghostty() {
    emulate -L zsh
    local idx rgb r g b
    for idx in {0..255}; do
      rgb=(${(s: :)$(_tc_rgb_by_index "$idx")})
      r=$rgb[1]; g=$rgb[2]; b=$rgb[3]
      printf 'palette = %d=%s\n' "$idx" "$(_tc_hex "$r" "$g" "$b")"
    done
  }

  if [[ "$mode" == "ghostty" ]]; then
    local payload
    payload="$(_tc_emit_ghostty)" || return 1
    print -r -- "$payload" | clipcopy_auto || return 1
    print "ghostty palette copied to clipboard"
    print
    print -r -- "$payload" | sed -n '1,12p'
    return 0
  fi

  local r g b start j val rgb

  echo -en "\n   +  "
  for i in {0..35}; do
    printf "%2d " $i
  done

  printf "\n\n %3d  " 0
  for i in {0..15}; do
    rgb=(${(s: :)$(_tc_rgb_by_index "$i")})
    r=$rgb[1]; g=$rgb[2]; b=$rgb[3]
    _tc_block "$r" "$g" "$b"
    printf " "
  done

  for i in {0..5}; do
    start=$(( i * 36 + 16 ))
    printf "\n\n %3d  " "$start"
    for j in {0..35}; do
      val=$(( start + j ))
      rgb=(${(s: :)$(_tc_rgb_by_index "$val")})
      r=$rgb[1]; g=$rgb[2]; b=$rgb[3]
      _tc_block "$r" "$g" "$b"
      printf " "
    done
  done

  printf "\n\n %3d  " 232
  for i in {232..255}; do
    rgb=(${(s: :)$(_tc_rgb_by_index "$i")})
    r=$rgb[1]; g=$rgb[2]; b=$rgb[3]
    _tc_block "$r" "$g" "$b"
    printf " "
  done

  echo -e "\n"
}

# File & directory
alias ls='eza \
-l \
--hyperlink \
--color=always \
--no-time \
--no-user \
'

alias oc="opencode"
alias nvim='~/bin/nvim-0.11.7/bin/nvim'
alias bibr='~/2_areas/development/tuis/bibr/target/release/bibr'

# Semantic anchors
typeset -gA J
J[.]="$HOME/.config"
J[v]="$HOME/.config/nvim"
J[1]="$HOME/1_projects"
J[2]="$HOME/2_areas"
J[3]="$HOME/3_resources"
J[c]="$HOME/2_areas/knowledge_management/blog/docs/corpus"

# g(go, cd)
g() { builtin cd -- "${J[$1]:-$HOME}/${2:-}"; }

# v(nvim)
v() {
  local key=$1
  shift
  g "$key"
  nvim "$@"
}

# Nav to parent directory
gg() { builtin cd ../; }

alias f='fzf'

# source ~/.zshrc
alias zz='exec zsh'

# Git shortcuts
alias gs='git status -sb'
alias ga='git add'
alias gaa='git add .'
alias gc='git commit -v'

# Development tools
alias python='/opt/homebrew/bin/python3'
alias nvim12="$HOME/bin/nvim0.12/bin/nvim"
alias vi='nvim'
alias zj='zellij'
# alias pi='omp'

# Knowledge management
alias corpus="$CORPUS_DIR/corpus.zsh"

# =============================================================================
# 8. CUSTOM SCRIPTS & LOCAL OVERRIDES
# =============================================================================
# Place machine-specific or experimental configs here
# Example:
# source ~/.zshrc.local  # if exists

# End of ~/.zshrc



# pnpm
export PNPM_HOME="/Users/oQ/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end
