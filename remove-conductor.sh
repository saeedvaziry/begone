#!/bin/bash
# Removes Conductor (conductor.build), its settings and past chats.
# Your code in ~/conductor is kept if any of it is unsaved. Usage: ./remove-conductor.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Conductor" '.*/Conductor\.app/Contents/.*'

# The workspaces are worktrees of the clones beside them, so ~/conductor stays or goes as a whole.
# Other things are called conductor too: touch it only if this app's data is here.
data=("$LIB/Application Support"/com.conductor.app*)
if [ "${#data[@]}" -gt 0 ] && [ -d "$HOME/conductor/workspaces" ]; then add_work "$HOME/conductor"; fi

add_brew conductor
add_app_id "Conductor.app" com.conductor.app
add_bundle com.conductor.app
add "$HOME/.conductor"
add_key "com.conductor.app.production.settings"
add_key "com.conductor.app.production.secrets"

run_removal "Conductor"
