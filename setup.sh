#!/usr/bin/env bash

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CORE_BREWFILE="$REPO_DIR/Brewfile"
WORK_BREWFILE="$REPO_DIR/Brewfile.work"
BACKUP_DIR="${DOTFILES_BACKUP_DIR:-$HOME/.dotfiles-backups/$(date +%Y%m%d-%H%M%S)}"

failures=0
warnings=0

usage() {
    cat <<'EOF'
Usage:
  ./setup.sh plan [core|work|all]
  ./setup.sh apply [core|work|all]
  ./setup.sh doctor [core|work|all]
  ./setup.sh iterm [plan|apply|check]
  ./setup.sh macos
  ./setup.sh learn

The default command is plan. The default profile is all.
EOF
}

note() {
    printf '• %s\n' "$1"
}

pass() {
    printf '✓ %s\n' "$1"
}

warn() {
    printf '! %s\n' "$1"
    warnings=$((warnings + 1))
}

fail() {
    printf '✗ %s\n' "$1"
    failures=$((failures + 1))
}

validate_profile() {
    case "$1" in
        core|work|all) ;;
        *)
            printf 'Unknown profile: %s\n\n' "$1" >&2
            usage >&2
            exit 64
            ;;
    esac
}

davit_supported() {
    local major_version

    [ "$(uname -m)" = "arm64" ] || return 1
    command -v sw_vers >/dev/null 2>&1 || return 1
    major_version="$(sw_vers -productVersion | cut -d. -f1)"
    [ "$major_version" -ge 15 ]
}

note_davit_support() {
    local profile="$1"

    if [ "$profile" != "core" ] && ! davit_supported; then
        warn "Davit requires Apple silicon and macOS 15 or later; it will be skipped"
    fi
}

brewfiles_for_profile() {
    case "$1" in
        core)
            printf '%s\n' "$CORE_BREWFILE"
            ;;
        work)
            printf '%s\n' "$CORE_BREWFILE" "$WORK_BREWFILE"
            ;;
        all)
            printf '%s\n' "$CORE_BREWFILE" "$WORK_BREWFILE"
            ;;
    esac
}

links() {
    cat <<EOF
$REPO_DIR/.zshenv|$HOME/.zshenv
$REPO_DIR/.zshrc|$HOME/.zshrc
$REPO_DIR/.gitconfig|$HOME/.gitconfig
$REPO_DIR/config/git/ignore|$HOME/.config/git/ignore
$REPO_DIR/config/zed/settings.json|$HOME/.config/zed/settings.json
$REPO_DIR/config/iterm2/rc.json|$HOME/Library/Application Support/iTerm2/DynamicProfiles/rc.json
$REPO_DIR/config/ghostty/config|$HOME/.config/ghostty/config
$REPO_DIR/oh-my-zsh/themes/edvardm.zsh-theme|$HOME/.oh-my-zsh/themes/edvardm.zsh-theme
EOF
}

print_plan() {
    local profile="$1"
    local brewfile source target

    printf 'do-my-mac plan · %s profile\n\n' "$profile"
    note "Verify macOS and Xcode Command Line Tools"
    note "Install Homebrew when missing"

    while IFS= read -r brewfile; do
        note "Reconcile packages in ${brewfile#$REPO_DIR/}"
    done < <(brewfiles_for_profile "$profile")
    note_davit_support "$profile"

    note "Install Oh My Zsh when missing"
    while IFS='|' read -r source target; do
        note "Link ${source#$REPO_DIR/} → ${target#$HOME/}"
    done < <(links)

    printf '\nExisting unmanaged files are moved to:\n  %s\n' "$BACKUP_DIR"
    printf '\nCoding-friendly macOS preferences are opt-in:\n  ./setup.sh macos\n'
    printf '\nTracked iTerm2 application preferences are opt-in:\n  ./setup.sh iterm apply\n'
    printf '\nThe guided onboarding is available after setup:\n  ./setup.sh learn\n'
}

load_homebrew() {
    if command -v brew >/dev/null 2>&1; then
        return
    fi

    if [ -x /opt/homebrew/bin/brew ]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -x /usr/local/bin/brew ]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
}

install_xcode_tools() {
    if xcode-select -p >/dev/null 2>&1; then
        pass "Xcode Command Line Tools"
        return
    fi

    note "Opening the Xcode Command Line Tools installer"
    xcode-select --install
    printf '\nFinish the Apple installer, then rerun ./setup.sh apply.\n'
    exit 2
}

install_homebrew() {
    load_homebrew
    if command -v brew >/dev/null 2>&1; then
        pass "Homebrew"
        return
    fi

    note "Installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    load_homebrew

    if ! command -v brew >/dev/null 2>&1; then
        printf 'Homebrew installed but is not available in PATH. Start a new shell and rerun setup.\n' >&2
        exit 1
    fi
}

install_brewfiles() {
    local profile="$1"
    local brewfile

    while IFS= read -r brewfile; do
        note "Checking ${brewfile#$REPO_DIR/}"
        if HOMEBREW_BUNDLE_NO_UPGRADE=1 brew bundle check --file="$brewfile" >/dev/null 2>&1; then
            pass "${brewfile#$REPO_DIR/} is satisfied"
        else
            HOMEBREW_BUNDLE_NO_UPGRADE=1 brew bundle install --file="$brewfile"
        fi
    done < <(brewfiles_for_profile "$profile")
}

install_oh_my_zsh() {
    if [ -d "$HOME/.oh-my-zsh" ]; then
        pass "Oh My Zsh"
        return
    fi

    note "Installing Oh My Zsh"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
        "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
        "" --unattended
}

link_file() {
    local source="$1"
    local target="$2"
    local relative backup

    if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
        pass "${target#$HOME/}"
        return
    fi

    if [ -e "$target" ] || [ -L "$target" ]; then
        relative="${target#$HOME/}"
        backup="$BACKUP_DIR/$relative"
        mkdir -p "$(dirname "$backup")"
        mv "$target" "$backup"
        chmod -R go-rwx "$backup" 2>/dev/null || true
        note "Backed up $relative"
    fi

    mkdir -p "$(dirname "$target")"
    ln -s "$source" "$target"
    pass "Linked ${target#$HOME/}"
}

link_configs() {
    local source target

    while IFS='|' read -r source target; do
        link_file "$source" "$target"
    done < <(links)
}

apply_setup() {
    local profile="$1"

    if [ "$(uname -s)" != "Darwin" ]; then
        printf 'do-my-mac supports macOS only.\n' >&2
        exit 1
    fi

    printf 'Applying do-my-mac · %s profile\n\n' "$profile"
    note_davit_support "$profile"
    install_xcode_tools
    install_homebrew
    install_brewfiles "$profile"
    install_oh_my_zsh
    link_configs

    printf '\nSetup applied. Run ./setup.sh doctor %s to verify it.\n' "$profile"
}

check_command() {
    if command -v "$1" >/dev/null 2>&1; then
        pass "$1"
    else
        fail "$1 is missing"
    fi
}

check_app() {
    if [ -d "/Applications/$1.app" ] || [ -d "$HOME/Applications/$1.app" ]; then
        pass "$1"
    else
        fail "$1 is missing"
    fi
}

check_bundle() {
    local brewfile="$1"

    if HOMEBREW_BUNDLE_NO_UPGRADE=1 brew bundle check --file="$brewfile" >/dev/null 2>&1; then
        pass "${brewfile#$REPO_DIR/}"
    else
        fail "${brewfile#$REPO_DIR/} has missing packages"
    fi
}

check_link() {
    local source="$1"
    local target="$2"

    if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
        pass "${target#$HOME/}"
    elif [ -e "$target" ] || [ -L "$target" ]; then
        fail "${target#$HOME/} is unmanaged or points elsewhere"
    else
        fail "${target#$HOME/} is missing"
    fi
}

check_secret_hygiene() {
    local file
    local found=0

    for file in \
        "$HOME/.zshenv" \
        "$HOME/.zshrc" \
        "$HOME/.config/dotfiles/env.zsh" \
        "$HOME/.config/dotfiles/shell.local.zsh" \
        "$HOME/.config/dotfiles/secrets.env"; do
        [ -f "$file" ] || continue
        if grep -E '^[[:space:]]*(export[[:space:]]+)?[A-Za-z_][A-Za-z0-9_]*(KEY|TOKEN|SECRET|PASSWORD)[[:space:]]*=' "$file" \
            | grep -Ev '=[[:space:]]*(\$|op://|"\$)' >/dev/null 2>&1; then
            found=1
        fi
    done

    if [ "$found" -eq 0 ]; then
        pass "No likely plaintext secrets in shell or local config files"
    else
        fail "Likely plaintext secrets found in shell or local config files"
    fi
}

run_doctor() {
    local profile="$1"
    local brewfile source target

    printf 'do-my-mac doctor · %s profile\n\n' "$profile"

    if [ "$(uname -s)" = "Darwin" ]; then
        pass "macOS"
    else
        fail "This is not macOS"
    fi

    if xcode-select -p >/dev/null 2>&1; then
        pass "Xcode Command Line Tools"
    else
        fail "Xcode Command Line Tools are missing"
    fi

    load_homebrew
    check_command brew
    if command -v brew >/dev/null 2>&1; then
        while IFS= read -r brewfile; do
            check_bundle "$brewfile"
        done < <(brewfiles_for_profile "$profile")
    fi

    while IFS='|' read -r source target; do
        check_link "$source" "$target"
    done < <(links)

    check_app "1Password"
    check_app "iTerm"
    check_app "Ghostty"
    check_app "Zed"
    if [ "$profile" != "core" ] && davit_supported; then
        check_app "Davit"
    elif [ "$profile" != "core" ]; then
        warn "Davit is unsupported on this Mac and was skipped"
    fi
    check_command op
    check_command gh
    check_command mise
    check_secret_hygiene

    if command -v gh >/dev/null 2>&1; then
        if gh auth status >/dev/null 2>&1; then
            pass "GitHub authentication"
        else
            warn "GitHub CLI needs authentication"
        fi
    fi

    if command -v gitleaks >/dev/null 2>&1; then
        if gitleaks git --no-banner --redact=100 "$REPO_DIR" >/dev/null 2>&1 \
            && gitleaks dir --no-banner --redact=100 "$REPO_DIR" >/dev/null 2>&1; then
            pass "Repository secret scan"
        else
            fail "Repository secret scan found a problem"
        fi
    else
        warn "gitleaks is unavailable, so the repository secret scan was skipped"
    fi

    printf '\nDoctor finished with %s failure(s) and %s warning(s).\n' "$failures" "$warnings"
    [ "$failures" -eq 0 ]
}

command_name="${1:-plan}"
profile="${2:-all}"

case "$command_name" in
    plan)
        validate_profile "$profile"
        print_plan "$profile"
        ;;
    apply)
        validate_profile "$profile"
        apply_setup "$profile"
        ;;
    doctor)
        validate_profile "$profile"
        run_doctor "$profile"
        ;;
    iterm)
        "$REPO_DIR/config/iterm2/defaults.sh" "${2:-plan}"
        ;;
    macos)
        "$REPO_DIR/macos/defaults.sh" apply
        ;;
    learn)
        open "$REPO_DIR/claude.rc/onboarding.html"
        ;;
    help|-h|--help)
        usage
        ;;
    *)
        printf 'Unknown command: %s\n\n' "$command_name" >&2
        usage >&2
        exit 64
        ;;
esac
