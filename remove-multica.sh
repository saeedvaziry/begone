#!/bin/bash
# Removes Multica, its daemon and its data. Workspaces with unsaved git work are kept.
# Usage: ./remove-multica.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Multica" '(.*/)?multica|.*/Multica\.app/Contents/.*' "multica daemon stop --force"

add_brew multica
add_app "Multica.app"
add_bundle ai.multica.desktop
add_jobs_like ai.multica.daemon
add "$LIB/Application Support/Multica" "$HOME/.multica" "$HOME/.local/bin/multica"
if [ -f /usr/local/bin/multica ]; then note "/usr/local/bin/multica is kept. Remove it with: sudo rm /usr/local/bin/multica"; fi
add_work "$HOME/multica_workspaces" "$HOME"/multica_workspaces_*
# The PATH line below this comment stays: other tools use that folder too.
add_rc '^# Added by Multica installer$'

run_removal "Multica"
