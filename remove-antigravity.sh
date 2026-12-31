#!/bin/bash
# Removes Google Antigravity (the agy CLI), its login and every past conversation.
# ~/.gemini goes too: only Antigravity uses it on this Mac.
# Usage: ./remove-antigravity.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Antigravity" '(.*/)?agy|.*/Antigravity\.app/Contents/.*|.*/\.gemini/antigravity.*'

add_app "Antigravity.app"
add "$HOME/.local/bin/agy" "$HOME/.gemini" "$HOME/.antigravity" "$HOME/.cache/antigravity"
add "$LIB/Application Support/antigravity" "$LIB/Logs/Antigravity"
add_bundle com.google.antigravity
add_undo .gemini .antigravity
add_key "gemini" "antigravity"
add_ls_handler 'com\.google\.antigravity|^antigravity$'
add_auth_warning 'Antigravity\.app|com\.google\.antigravity'
add_edit "$FISH_CONFIG" '\.antigravity/antigravity/bin'
# The PATH line below this comment stays: other tools use ~/.local/bin too.
add_edit "$HOME/.profile" '^# Added by Antigravity CLI installer$'

if [ -d "$HOME/.gemini/config/skills" ]; then
  note "$HOME/.gemini/config/skills (e.g. Paseo skills for Gemini/Antigravity) will be removed along with $HOME/.gemini."
fi

run_removal "Antigravity"
