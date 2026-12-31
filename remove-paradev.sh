#!/bin/bash
# Removes Paradev, which used to be called Superset (the agent app, not Apache Superset), its data
# and what it plants in other agents. Git worktrees with unsaved work are kept.
# Usage: ./remove-paradev.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Paradev" '.*/Paradev\.app/Contents/.*|.*/\.(paradev|superset)/.*'

add_brew paradev
add_app_id "Paradev.app" com.superset.desktop
add_app_id "Superset.app" com.superset.desktop
add_bundle com.superset.desktop
add_job sh.superset.host
add "$LIB"/{"Application Support",Logs}/Paradev
if [ -d "$LIB/Preferences" ] && [ -e "$LIB/Preferences/com.superset.desktop.plist" ]; then add "$LIB"/{"Application Support",Logs}/Superset; fi

add_links "$HOME/.paradev" "$HOME/.superset"
add_home "$HOME/.paradev" worktrees
if [ -L "$HOME/.superset" ]; then add "$HOME/.superset"; else add_home "$HOME/.superset" worktrees; fi
add "$HOME"/.claude-paradev-*
add_key "Paradev Safe Storage" "Paradev Key"
add_key "Superset Safe Storage" "Superset Key"
add_rc '^# Paradev CLI$'
add_rc_path .paradev/runtime/bin

add "$HOME/.config/opencode/plugin/superset-notify.js" "$HOME/.config/opencode/plugins/superset-notify" "$HOME/.config/amp/plugins/superset-lifecycle.ts"
add "$HOME"/.{pi,omp}/agent/extensions/superset-hooks.ts "$HOME/.grok/hooks/superset-notify.json" "$HOME/.claude/skills/paradev"
note_hooks "Paradev" 'SUPERSET_HOME_DIR|superset[- ]managed'

run_removal "Paradev"
