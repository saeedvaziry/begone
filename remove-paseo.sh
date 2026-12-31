#!/bin/bash
# Removes Paseo, its daemon, its data and the skills it adds to other agents.
# Git worktrees with unsaved work are kept. Usage: ./remove-paseo.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Paseo" '.*/Paseo\.app/Contents/.*|Paseo (Supervisor|Daemon|Voice)' "paseo daemon stop --force"

add_brew paseo
add_npm @getpaseo/cli @getpaseo/server
add_app "Paseo.app"
add_bundle sh.paseo.desktop
add "$LIB/Application Support/Paseo" "$LIB/Logs/Paseo" "$LIB/Caches/@getpaseodesktop-updater" "/private/tmp/paseo-$UID" "$TMP/paseo-$UID"
add_home "$HOME/.paseo" worktrees workspaces
# The PATH line below this comment stays: other tools use ~/.local/bin too.
add_rc '^# Added by Paseo$'

for skills in "$HOME"/.agents/skills "$HOME"/.claude/skills "$HOME"/.codex/skills "$HOME"/.gemini/config/skills; do
  for marker in "$skills"/*/.paseo-managed-files.json; do add "$(dirname "$marker")"; done
done
add "$HOME/.config/opencode/plugins/paseo-terminal-activity.js"
note_hooks "Paseo" 'PASEO_TERMINAL_ID'

run_removal "Paseo"
