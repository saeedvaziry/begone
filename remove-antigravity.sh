#!/bin/bash
# Removes Google Antigravity (the app, the IDE and the agy CLI), its login and every past conversation.
# Usage: ./remove-antigravity.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Antigravity" '(.*/)?agy|.*/Antigravity( IDE)?\.app/Contents/.*|.*/\.gemini/antigravity.*'

add_brew antigravity antigravity-ide antigravity-cli
add_app "Antigravity.app" "Antigravity IDE.app"
add "$HOME/.local/bin/agy" "$HOME/.antigravity" "$HOME/.cache/antigravity" "$HOME/.antigravity-ide" "$HOME/.antigravity-ide-server"

# Gemini CLI uses ~/.gemini too, so take all of it only if Gemini CLI isn't there.
if [ -e "$HOME/.gemini/settings.json" ] || [ -e "$HOME/.gemini/oauth_creds.json" ] || [ -e "$HOME/.gemini/google_accounts.json" ]; then
  add "$HOME/.gemini"/antigravity* "$HOME/.gemini/config"
  note "the rest of $HOME/.gemini belongs to Gemini CLI. Run ./remove-gemini.sh to remove it too."
else
  add "$HOME/.gemini"
fi
add "$LIB/Application Support/antigravity" "$LIB/Application Support/Antigravity IDE" "$LIB/Logs/Antigravity"
add_bundle com.google.antigravity com.google.antigravity-ide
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
