#!/bin/bash
# Removes opencode and its leftovers. Usage: ./remove-opencode.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "opencode" '(.*/)?(opencode|OpenCode)|.*/OpenCode\.app/Contents/.*'

add_brew opencode opencode-v2 opencode-desktop
add_npm opencode-ai
add_app "OpenCode.app"
add "$HOME/.opencode" "$HOME/.config/opencode" "$HOME/.cache/opencode" "$HOME/.local/bin/opencode"
add "$HOME/.local/share/opencode" "$HOME/.local/state/opencode"
add "$LIB"/{"Application Support",Caches,HTTPStorages,Logs,WebKit,"Saved Application State"}/ai.opencode.*
add "$LIB"/Preferences/ai.opencode.*.plist "$LIB"/Preferences/ByHost/ai.opencode.*.plist
add "$LIB"/{"Application Support",Caches}/co.anomaly.opencode
add_undo .config%opencode .opencode
add_key "OpenCode Safe Storage" "OpenCode Key"

if [ -d /opt/homebrew/Library/Taps/anomalyco/homebrew-tap ]; then note "the Homebrew tap anomalyco/tap is kept, because other packages can come from it."; fi
note ".opencode folders inside your projects are kept, because they may be part of those repos."

run_removal "opencode"
