#!/bin/bash
# Removes the Kilo Code CLI, its login and past sessions. Git worktrees with unsaved work are kept.
# Usage: ./remove-kilo.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Kilo Code" '(.*/)?(kilo|kilocode)|.*/\.kilo/bin/.*'

add_brew kilo
add_npm @kilocode/cli
add_links "$HOME/.kilo"
add "$HOME/.kilo" "$HOME/.kilocode" "$HOME/.cache/kilo" "$HOME/.local/state/kilo" "$TMP/kilo"
if [ -d "$HOME/.config/kilo" ]; then
  add "$HOME/.config/kilo"
  note "the Kilo extension in VS Code uses ~/.config/kilo too, so it will lose its settings."
fi
add_home "$HOME/.local/share/kilo" worktree
add_rc '^# kilo$'
add_rc_path .kilo/bin

run_removal "Kilo Code"
