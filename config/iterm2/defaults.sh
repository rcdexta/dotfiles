#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_FILE="$SCRIPT_DIR/rc.json"
PROFILE_TARGET="$HOME/Library/Application Support/iTerm2/DynamicProfiles/rc.json"
PREFERENCES_DOMAIN="${ITERM2_PREFERENCES_DOMAIN:-com.googlecode.iterm2}"
PROFILE_GUID="55034766-E480-4158-85C3-D7A0938A4D55"

preferences() {
    cat <<EOF
string|Default Bookmark Guid|$PROFILE_GUID
bool|AlwaysOpenWindowAtStartup|true
string|AppleWindowTabbingMode|manual
bool|DimBackgroundWindows|false
bool|DimInactiveSplitPanes|true
bool|DimOnlyText|true
float|SplitPaneDimmingAmount|0.2
bool|HideScrollbar|true
bool|HideTab|false
bool|PreserveWindowSizeWhenTabBarVisibilityChanges|true
bool|RestoreWindowsToSameSpaces|true
bool|ShowFullScreenTabBar|false
bool|SUAutomaticallyUpdate|true
EOF
}

usage() {
    cat <<'EOF'
Usage: config/iterm2/defaults.sh [plan|apply|check]

The default action is plan. Quit iTerm2 before apply.
EOF
}

expected_value() {
    case "$1:$2" in
        bool:true) printf '1' ;;
        bool:false) printf '0' ;;
        *) printf '%s' "$2" ;;
    esac
}

plan() {
    local preference_type preference_key preference_value

    printf 'iTerm2 preference plan\n\n'
    printf '• Make the tracked RC dynamic profile the default\n'
    printf '• Keep tabs visible and the scrollbar hidden\n'
    printf '• Dim inactive split text without dimming whole windows\n'
    printf '• Preserve window size, Spaces, and automatic updates\n'
    printf '\nPreferences:\n'
    while IFS='|' read -r preference_type preference_key preference_value; do
        printf '  %s = %s\n' "$preference_key" "$preference_value"
    done < <(preferences)
    printf '\nNo preferences were changed.\n'
}

require_ready_state() {
    local tracked_guid

    if [ "$(uname -s)" != "Darwin" ]; then
        printf 'iTerm2 preferences require macOS.\n' >&2
        exit 1
    fi

    if [ ! -d "/Applications/iTerm.app" ] && [ ! -d "$HOME/Applications/iTerm.app" ]; then
        printf 'iTerm2 is not installed. Run ./setup.sh apply first.\n' >&2
        exit 1
    fi

    if [ ! -L "$PROFILE_TARGET" ] || [ "$(readlink "$PROFILE_TARGET")" != "$PROFILE_FILE" ]; then
        printf 'The tracked iTerm2 profile is not linked. Run ./setup.sh apply first.\n' >&2
        exit 1
    fi

    tracked_guid="$(plutil -extract Profiles.0.Guid raw -o - -- "$PROFILE_FILE" 2>/dev/null || true)"
    if [ "$tracked_guid" != "$PROFILE_GUID" ]; then
        printf 'The tracked iTerm2 profile is invalid or has an unexpected GUID.\n' >&2
        exit 1
    fi

    if pgrep -x iTerm2 >/dev/null 2>&1; then
        printf 'Quit iTerm2 before applying preferences. Run this from Ghostty or another terminal.\n' >&2
        exit 2
    fi
}

apply_preferences() {
    local preference_type preference_key preference_value

    require_ready_state
    while IFS='|' read -r preference_type preference_key preference_value; do
        defaults write "$PREFERENCES_DOMAIN" "$preference_key" "-$preference_type" "$preference_value"
        printf '✓ %s\n' "$preference_key"
    done < <(preferences)
    printf '\niTerm2 preferences applied. Open iTerm2 and choose the RC profile if an existing window is still using another profile.\n'
}

check_preferences() {
    local preference_type preference_key preference_value expected actual tracked_guid tracked_name
    local failures=0

    tracked_guid="$(plutil -extract Profiles.0.Guid raw -o - -- "$PROFILE_FILE" 2>/dev/null || true)"
    tracked_name="$(plutil -extract Profiles.0.Name raw -o - -- "$PROFILE_FILE" 2>/dev/null || true)"
    if plutil -convert xml1 -o /dev/null -- "$PROFILE_FILE" >/dev/null 2>&1 \
        && [ "$tracked_guid" = "$PROFILE_GUID" ] && [ "$tracked_name" = "RC" ]; then
        printf '✓ Dynamic profile is valid\n'
    else
        printf '✗ Dynamic profile is invalid\n'
        failures=$((failures + 1))
    fi

    if [ -L "$PROFILE_TARGET" ] && [ "$(readlink "$PROFILE_TARGET")" = "$PROFILE_FILE" ]; then
        printf '✓ Dynamic profile link\n'
    else
        printf '✗ Dynamic profile link\n'
        failures=$((failures + 1))
    fi

    while IFS='|' read -r preference_type preference_key preference_value; do
        expected="$(expected_value "$preference_type" "$preference_value")"
        actual="$(defaults read "$PREFERENCES_DOMAIN" "$preference_key" 2>/dev/null || true)"
        if [ "$actual" = "$expected" ]; then
            printf '✓ %s\n' "$preference_key"
        else
            printf '✗ %s, expected %s and found %s\n' "$preference_key" "$expected" "${actual:-unset}"
            failures=$((failures + 1))
        fi
    done < <(preferences)

    printf '\niTerm2 check finished with %s failure(s).\n' "$failures"
    [ "$failures" -eq 0 ]
}

action="${1:-plan}"
case "$action" in
    plan) plan ;;
    apply) apply_preferences ;;
    check) check_preferences ;;
    *)
        usage >&2
        exit 64
        ;;
esac
