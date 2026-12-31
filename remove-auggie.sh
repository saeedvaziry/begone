#!/bin/bash
# Removes Auggie, Augment's CLI agent, its login and past sessions.
# Git worktrees with unsaved work are kept. Usage: ./remove-auggie.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Auggie" '(.*/)?auggie'

add_npm @augmentcode/auggie
add_home "$HOME/.augment" worktrees

run_removal "Auggie"
