#!/usr/bin/env bash

set -euo pipefail

command_name="${1:-plan}"
failures=0

show_plan() {
    cat <<'EOF'
Coding-friendly macOS preferences:
  • Fast key repeat
  • No automatic capitalization, smart quotes, or smart dashes
  • Expanded save and print dialogs
  • Finder extensions, path bar, status bar, and list view
  • Auto-hidden compact Dock without recent applications
  • Screenshots saved in ~/Pictures/Screenshots

Apply with: ./setup.sh macos
EOF
}

write_defaults() {
    mkdir -p "$HOME/Pictures/Screenshots"

    defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
    defaults write NSGlobalDomain InitialKeyRepeat -int 15
    defaults write NSGlobalDomain KeyRepeat -int 2
    defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
    defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
    defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
    defaults write NSGlobalDomain AppleShowAllExtensions -bool true
    defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
    defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
    defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
    defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

    defaults write com.apple.finder ShowPathbar -bool true
    defaults write com.apple.finder ShowStatusBar -bool true
    defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
    defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

    defaults write com.apple.dock autohide -bool true
    defaults write com.apple.dock show-recents -bool false
    defaults write com.apple.dock tilesize -int 32

    defaults write com.apple.screencapture location -string "$HOME/Pictures/Screenshots"

    killall Dock >/dev/null 2>&1 || true
    killall Finder >/dev/null 2>&1 || true
    printf 'macOS preferences applied. Some applications may need to be restarted.\n'
}

check_default() {
    local domain="$1"
    local key="$2"
    local expected="$3"
    local actual

    actual="$(defaults read "$domain" "$key" 2>/dev/null || true)"
    if [ "$actual" = "$expected" ]; then
        printf '✓ %s\n' "$key"
    else
        printf '✗ %s, expected %s and found %s\n' "$key" "$expected" "${actual:-unset}"
        failures=$((failures + 1))
    fi
}

run_doctor() {
    check_default NSGlobalDomain ApplePressAndHoldEnabled 0
    check_default NSGlobalDomain InitialKeyRepeat 15
    check_default NSGlobalDomain KeyRepeat 2
    check_default NSGlobalDomain NSAutomaticCapitalizationEnabled 0
    check_default NSGlobalDomain NSAutomaticDashSubstitutionEnabled 0
    check_default NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled 0
    check_default NSGlobalDomain AppleShowAllExtensions 1
    check_default com.apple.finder ShowPathbar 1
    check_default com.apple.finder ShowStatusBar 1
    check_default com.apple.finder FXPreferredViewStyle Nlsv
    check_default com.apple.finder FXDefaultSearchScope SCcf
    check_default com.apple.dock autohide 1
    check_default com.apple.dock show-recents 0
    check_default com.apple.dock tilesize 32
    check_default com.apple.screencapture location "$HOME/Pictures/Screenshots"

    [ "$failures" -eq 0 ]
}

case "$command_name" in
    plan)
        show_plan
        ;;
    apply)
        write_defaults
        ;;
    doctor)
        run_doctor
        ;;
    *)
        printf 'Usage: macos/defaults.sh [plan|apply|doctor]\n' >&2
        exit 64
        ;;
esac
