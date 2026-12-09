# Shared by Linux and macOS. Settings for one machine go in ~/.config/fish.local.

## Environment
set -gx EDITOR nvim
set -gx UV_PUBLISH_USERNAME root
# Claude Code runs its own commands in this shell. It does not support fish.
set -gx CLAUDE_CODE_SHELL (command -s bash)

# fish_add_path skips directories that do not exist.
if test (uname) = Darwin
    fish_add_path -gP /opt/homebrew/bin /opt/homebrew/opt/postgresql@16/bin /Applications/Docker.app/Contents/Resources/bin
    fish_add_path -gPa ~/Library/Python/3.13/bin
    set -gx OPENSSL_ROOT_DIR /opt/homebrew/opt/openssl@3
end

# Newest installed node. nvm itself does not run in fish: use `zsh -ic 'nvm install 26'`.
set -l node (path sort ~/.nvm/versions/node/*/bin ~/.config/nvm/versions/node/*/bin)
fish_add_path -gP ~/.opencode/bin $node[-1] ~/.atuin/bin ~/.cargo/bin ~/.local/bin
fish_add_path -gPa /usr/local/cuda/bin

# Everything below is for a shell that you type in, not for scripts.
status is-interactive; or return

set -g fish_greeting
test -f ~/.secrets/keys.sh; and source ~/.secrets/keys.sh
test "$TERM" = xterm-ghostty; and set -gx TERM xterm-256color

## Abbreviations: these expand on the command line when you press space or enter
set -gx BAT_STYLE header,rule,changes,numbers
abbr -a cat bat
abbr -a pcat bat --plain --no-pager
abbr -a grep rg
abbr -a find fd
abbr -a du dust
command -q duf; and abbr -a df duf
abbr -a vim nvim
abbr -a vi nvim
test "$TERM" = xterm-kitty; and abbr -a ssh kitty +kitten ssh

## Listings
alias ls 'eza -alg --group-directories-first --icons'
alias ll 'eza -lg --group-directories-first --icons'
alias la 'eza -a --group-directories-first --icons'
alias lt 'eza -aT --group-directories-first --icons'
alias lg 'eza -al --group-directories-first --icons --git'
alias l. 'eza -ad .*'

test (uname) = Darwin; and alias tailscale /Applications/Tailscale.app/Contents/MacOS/Tailscale

## Functions
function cdw -d 'Pick a work directory and go to it'
    set -l dir (path filter -d ~/bmct/* | fzf --preview=)
    and cd $dir
end

function new-workspace -d 'Pick a work directory and open claude, nvim and a shell in a tmux window'
    cdw; or return
    set -l top_left (tmux new-window -P -F '#{pane_id}' -c $PWD claude)
    tmux split-window -v -l 25% -c $PWD -t $top_left
    tmux split-window -h -l 50% -c $PWD -t $top_left nvim
end

# Agents start zsh for their commands. This variable tells .zshrc to leave
# cat, grep and find alone in those shells.
function claude --wraps claude
    AGENT_PLAIN_TOOLS=1 command claude $argv
end
function codex --wraps codex
    AGENT_PLAIN_TOOLS=1 command codex $argv
end

## Tools: fzf has Ctrl+T and Alt+C. atuin loads last, so it gets Ctrl+R.
set -gx FZF_DEFAULT_COMMAND 'fd --type f'
set -gx FZF_DEFAULT_OPTS "--height 40% --preview 'bat --color=always --style=numbers --line-range=:500 {}'"
set -gx FZF_CTRL_R_OPTS --no-preview
command -q fzf; and fzf --fish | source
command -q atuin; and atuin init fish | source

test -f ~/.config/fish.local; and source ~/.config/fish.local
