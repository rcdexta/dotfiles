export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_THEME="edvardm"

zstyle ':omz:update' mode reminder
zstyle ':omz:update' frequency 14

# Completion files installed by tools
fpath=(
    "$HOME/.zfunc"
    "$HOME/.grok/completions/zsh"
    $fpath
)

plugins=(git aliases branch)
source "$ZSH/oh-my-zsh.sh"

# Durable, deduplicated history shared across terminal sessions.
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=200000
SAVEHIST=200000
setopt extended_history hist_expire_dups_first hist_fcntl_lock
setopt hist_ignore_all_dups hist_ignore_space hist_reduce_blanks hist_save_no_dups
setopt share_history

# Predictable editing and completion. Right Option is Meta in the iTerm profile.
bindkey -e
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

if [ -n "${HOMEBREW_PREFIX:-}" ] \
    && [ -r "$HOMEBREW_PREFIX/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh" ]; then
    source "$HOMEBREW_PREFIX/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh"
fi

# Tool activation
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh)"
else
    [ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
    command -v pyenv >/dev/null 2>&1 && eval "$(pyenv init - zsh --no-rehash)"
fi

command -v fzf >/dev/null 2>&1 && source <(fzf --zsh)

[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Claude Code provider switching. The token must already be supplied by a
# secret-aware shell, such as one started with 1Password CLI.
use-deepseek() {
    if [ -z "${DEEPSEEK_API_KEY:-}" ]; then
        echo "DEEPSEEK_API_KEY is not loaded"
        return 1
    fi

    export ANTHROPIC_BASE_URL="https://api.deepseek.com/anthropic"
    export ANTHROPIC_AUTH_TOKEN="$DEEPSEEK_API_KEY"
    export API_TIMEOUT_MS=600000
    # DeepSeek's Claude Code integration uses this suffix for Pro's 1M context.
    export ANTHROPIC_MODEL="deepseek-v4-pro[1m]"
    export ANTHROPIC_DEFAULT_OPUS_MODEL="deepseek-v4-pro[1m]"
    export ANTHROPIC_DEFAULT_SONNET_MODEL="deepseek-v4-pro[1m]"
    export ANTHROPIC_DEFAULT_HAIKU_MODEL="deepseek-v4-flash"
    export CLAUDE_CODE_SUBAGENT_MODEL="deepseek-v4-flash"
    export CLAUDE_CODE_EFFORT_LEVEL="max"
    echo "Switched Claude Code to DeepSeek v4"
}

use-claude() {
    unset ANTHROPIC_BASE_URL ANTHROPIC_AUTH_TOKEN API_TIMEOUT_MS
    unset ANTHROPIC_MODEL ANTHROPIC_DEFAULT_OPUS_MODEL
    unset ANTHROPIC_DEFAULT_SONNET_MODEL ANTHROPIC_DEFAULT_HAIKU_MODEL
    unset CLAUDE_CODE_SUBAGENT_MODEL CLAUDE_CODE_EFFORT_LEVEL
    echo "Switched Claude Code to Anthropic"
}

alias deepseek='use-deepseek && claude'
alias ccc='claude --dangerously-skip-permissions'
alias cod='codex --dangerously-bypass-approvals-and-sandbox'

# Everyday navigation and source-control helpers
alias ll='eza --long --group-directories-first --git'
alias la='eza --long --all --group-directories-first --git'
alias tree='eza --tree'

# Use iTerm2's native windows and panes with tmux persistence.
mux() {
    if [ "${TERM_PROGRAM:-}" != "iTerm.app" ]; then
        print -u2 'mux uses iTerm2 native tmux integration; open iTerm2 first'
        return 1
    fi

    command tmux -CC new-session -A -s "${1:-main}"
}

# Summation cluster shortcuts
alias fspods='watch kubectl get pods -n smn-agent-vm-fanatics --context sandbox-eks-v2'
alias fppods='watch kubectl get pods -n smn-agent-vm-fanatics --context production-eks-v2'
alias sspods='watch kubectl get pods -n smn-agent-vm-shared --context sandbox-eks-v2'
alias sppods='watch kubectl get pods -n smn-agent-vm-shared --context production-eks-v2'

# Optional tool paths
[ -d /Applications/SnowflakeCLI.app/Contents/MacOS ] && path=(/Applications/SnowflakeCLI.app/Contents/MacOS $path)
[ -d "$HOME/.omnara/bin" ] && path=("$HOME/.omnara/bin" $path)

# Untracked aliases and experiments can extend the shell without creating drift.
[ -r "$HOME/.config/dotfiles/shell.local.zsh" ] && source "$HOME/.config/dotfiles/shell.local.zsh"

# Interactive feedback loads last so it can observe every ZLE widget above.
if [ -n "${HOMEBREW_PREFIX:-}" ]; then
    ZSH_AUTOSUGGEST_STRATEGY=(history completion)
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#575653'
    [ -r "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ] \
        && source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
    [ -r "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] \
        && source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
