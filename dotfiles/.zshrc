# handle XDG_CONFIG_DIR not being set
if [ -z "${XDG_CONFIG_HOME}" ]; then
  export XDG_CONFIG_HOME="${HOME}/.config"
fi

export KITTY_CONFIG_DIRECTORY="~/.config/kitty"

# History
export HISTSIZE=1000000
export SAVEHIST=$HISTSIZE
export HISTFILE=~/.zshhistory
setopt EXTENDED_HISTORY

# Configure ZAP
[ -f "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh" ] && source "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh"
plug "zsh-users/zsh-autosuggestions"
plug "zsh-users/zsh-syntax-highlighting"
plug "greymd/docker-zsh-completion"

# Load and initialise completion system
autoload -Uz compinit && compinit

# Enable incremental completion
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s

# Use menu select to navigate through options
zstyle ':completion:*' menu select=long-list

# Avoid automatically completing the first match
zstyle ':completion:*' accept-exact false
# Only complete up to the first ambiguity
setopt noautomenu
setopt listambiguous

# key style
# bindkey -e
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[1;5C' emacs-forward-word
bindkey '^[[1;5D' emacs-backward-word
bindkey "^[[3~" delete-char

if [ -d $HOME/.local/bin ]; then
    if [[ ! :$PATH: == *:"$HOME/.local/bin":* ]] ; then
        export PATH=$HOME/.local/bin:$PATH
    fi
fi

. "$HOME/.cargo/env"

eval "$(starship init zsh)"

## Useful aliases
# use eza instead of ls
alias ls="eza -alg --color=always --group-directories-first --icons"      # preferred listing
alias la="eza -a --color=always --group-directories-first --icons"        # all files and dirs
alias ll="eza -lg --color=always --group-directories-first --icons"       # long format
alias lt="eza -aT --color=always --group-directories-first --icons"       # tree listing
alias l.="eza -a | egrep '^\.'"                                           # show only dot files
alias lg="eza -al --color=always --group-directories-first --icons --git" # git status

# use bat instead of cat
alias pcat="bat --plain --no-pager"

# Aliases that shadow POSIX tools. Coding agents re-source this file for every
# shell they spawn, so skipping the aliases here -- rather than unaliasing them
# before launch -- is what actually keeps the agents on the real binaries, and it
# leaves the aliases intact in this shell before, during, and after the agent runs.
#   AGENT_PLAIN_TOOLS -> set by the claude()/codex() wrappers at the end of this file
#   CLAUDECODE        -> set by Claude Code itself; covers launches that bypass the
#                        wrapper (e.g. the tmux panes in new-workspace)
if [[ -z "$AGENT_PLAIN_TOOLS$CLAUDECODE$CODEX_SANDBOX$CODEX_SANDBOX_NETWORK_DISABLED" ]]; then
  alias cat="bat --style='header,rule,changes,numbers'"
  alias grep="rg"
  alias find="fd"
  # register auto complete for commitizen
  eval "$(zoxide init --cmd cd zsh)"
  if [ -f "$HOME/.secrets/keys.sh" ]; then
      source "$HOME/.secrets/keys.sh"
  fi
fi

(( $+commands[duf] )) && alias df="duf"
alias du="dust"
# alias fzf="fzf \
#   --height 40% \
#   --preview 'bat --color=always --style=numbers --line-range=:500 {}'"


if [[ $TERM == "xterm-kitty" ]]; then
    alias ssh="kitty +kitten ssh"
fi

# alias vim
export EDITOR="$(which nvim)"
alias vim="$EDITOR"
alias vi="$EDITOR"

# math function
math() {
  python3 -c "from math import *; print($1)"
}

f2i() {
  ~/.local/bin/float_2_inch.py $1
}

# flutter setup
if [ -d "${HOME}/source/flutter" ]; then
  export PATH="$PATH:$HOME/source/flutter/bin"
fi

export FZF_CTRL_R_OPTS="--no-preview"
export FZF_DEFAULT_COMMAND='fd --type f'
export FZF_DEFAULT_OPTS="--height 40% --preview 'bat --color=always --style=numbers --line-range=:500 {}'"

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
[ -f ~/dotfiles/fzf/fzf-git.sh ] && source ~/dotfiles/fzf/fzf-git.sh

export SAMBA_USERNAME="botbuilt"

if [[ "$(uname)" == "Darwin" ]]; then
  test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"
  alias tailscale="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
  export PATH="/opt/homebrew/opt/postgresql@16/bin:$PATH"

  # docker path
  export PATH="/Applications/Docker.app/Contents/Resources/bin:$PATH"
  export OPENSSL_ROOT_DIR=/opt/homebrew/opt/openssl@3

  # add brew bin to path
  export PATH="/opt/homebrew/bin:${PATH}"
  export PATH=${PATH}:/Users/lucas/Library/Python/3.13/bin

  export STM32_PRG_PATH=/Applications/STMicroelectronics/STM32Cube/STM32CubeProgrammer/STM32CubeProgrammer.app/Contents/MacOs/bin
fi

export ZEPHYR_BASE=~/zephyrproject/zephyr

if [ -d $HOME/balena/bin ]; then
    if [[ ! :$PATH: == *:"$HOME/balena/bin":* ]] ; then
        export PATH=$HOME/balena/bin:$PATH
    fi
fi

export NVM_DIR="$HOME/.nvm"
[ -d "$HOME/.config/nvm" ] && NVM_DIR="$HOME/.config/nvm"  # mac
# Put the newest installed node on PATH now; load nvm itself on first use (nvm.sh costs ~0.6s).
# ponytail: ignores `nvm alias default`; pin a version in the glob if you need an older default.
() { (( $# )) && export PATH="$1:$PATH" } "$NVM_DIR"/versions/node/*/bin(NnOn)
nvm() { unfunction nvm; . "$NVM_DIR/nvm.sh" --no-use; . "$NVM_DIR/bash_completion"; nvm "$@" }

if [[ "$TERM" == "xterm-ghostty" ]]; then
  echo "Ghostty terminal detected, changing term to xterm-256color"
  export TERM="xterm-256color"
fi

alias cdw=". ~/.local/bin/cdw"

export BARTIB_FILE="$HOME/Nextcloud/time-tracker/tracker_file"
alias tt="bartib"

export UV_PUBLISH_USERNAME="root"


# opencode
export PATH=$HOME/.opencode/bin:$PATH

new-workspace() {
  cdw || return                                   # your existing fzf project picker; it cd's
  local dir="$PWD"
  local claude_cmd="claude"
  local nvim_cmd="nvim"

  # New window; capture the first pane's id so splits target it explicitly
  local top_left
  top_left=$(tmux new-window -P -F '#{pane_id}' -c "$dir" "$claude_cmd")

  # Bottom pane: full width, 25% height
  tmux split-window -v -l 25% -c "$dir" -t "$top_left"

  # Split the top pane into left/right, 50% each
  tmux split-window -h -l 50% -c "$dir" -t "$top_left" "$nvim_cmd"
}

# Launch coding agents with the real cat/grep/find (see the guarded alias block
# above). The assignment prefix only lands in the agent's environment -- it never
# touches this shell -- so the aliases survive the agent exiting.
claude() { AGENT_PLAIN_TOOLS=1 command claude "$@" }
codex()  { AGENT_PLAIN_TOOLS=1 command codex  "$@" }

CUDAPATH=/usr/local/cuda/bin
if [ -d "$CUDAPATH" ]; then
    if [[ ! :$PATH: == *:"$CUDAPATH":* ]] ; then
        export PATH=$PATH:$CUDAPATH
    fi
fi

if [ -f "$HOME/.atuin/bin/env" ]; then
  . "$HOME/.atuin/bin/env"
  eval "$(atuin init zsh)"
fi

# settings for this machine only; not in git
if [ -f ~/.zshrc.local ]; then
  . ~/.zshrc.local
fi
