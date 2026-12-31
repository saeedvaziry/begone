#!/bin/bash
# Removes opencode and its leftovers. Usage: ./remove-opencode.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "opencode" '(.*/)?(opencode|opencode-desktop|OpenCode)|.*/OpenCode( \(Rune\))?\.app/Contents/.*'

add_brew opencode opencode-v2 opencode-desktop
add_npm opencode-ai
add_app "OpenCode.app" "OpenCode (Rune).app"
add "$HOME/.opencode" "$HOME/.config/opencode" "$HOME/.cache/opencode" "$HOME/.local/bin/opencode"
add "$HOME/.local/share/opencode" "$HOME/.local/state/opencode"
add_bundle ai.opencode anomaly.opencode-rune co.anomaly.opencode
add "$LIB/Caches/rune"
add_undo .config%opencode .opencode
add_key "OpenCode Safe Storage" "OpenCode Key"
add_ls_handler 'ai\.opencode\.|anomaly\.opencode|^opencode(-rune)?$'
add_auth_warning 'OpenCode( \(Rune\))?\.app|ai\.opencode\.|anomaly\.opencode'

if [ -d /opt/homebrew/Library/Taps/anomalyco/homebrew-tap ]; then note "the Homebrew tap anomalyco/tap is kept, because other packages can come from it."; fi
note ".opencode folders inside your projects are kept, because they may be part of those repos."

run_removal "opencode"
