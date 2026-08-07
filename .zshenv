# Environment shared by interactive shells, scripts, SSH, and tmux.

if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

typeset -U path PATH
path=(
    "$HOME/.local/bin"
    "$HOME/.bun/bin"
    "$HOME/.composio"
    "$HOME/.fly/bin"
    $path
)

export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"

# Local machine configuration belongs here. Never put secrets in this repo.
[ -r "$HOME/.config/dotfiles/env.zsh" ] && source "$HOME/.config/dotfiles/env.zsh"
