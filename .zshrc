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

# Tool activation
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh)"
else
    [ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
    command -v pyenv >/dev/null 2>&1 && eval "$(pyenv init - zsh --no-rehash)"
fi

command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"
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
