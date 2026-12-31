#!/bin/bash
# Removes the Grok Build CLI, its login and past sessions. For the app of that name, once called
# Cursor, run ./remove-cursor.sh. Git worktrees with unsaved work are kept. Usage: ./remove-grok.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Grok" '(.*/)?(grok|agent-host)|.*/\.grok/.*'
if mount | grep -qF " on $HOME/.grok/"; then
  echo "Grok still has a working folder mounted in $HOME/.grok."
  stop_unless_dry_run "Grok and unmount it"
fi

add_brew grok-build
add_npm @xai-official/grok
add_links "$HOME/.grok"
add_home "$HOME/.grok" worktrees worktree_pool workspaces
add_jobs_like ai.x.grove
add "$HOME/.config/fish/completions"/{grok,gork}.fish
note_rc "Grok" '^# >>> grok installer >>>|^# agent-host: '

run_removal "Grok"
