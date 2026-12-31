#!/bin/bash
# Removes JetBrains Junie's CLI, its login and past sessions. Leaves JetBrains IDEs alone.
# Git worktrees with unsaved work are kept. Usage: ./remove-junie.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Junie" '(.*/)?junie|.*/\.local/share/junie(-local)?/.*'

add_brew junie
add_npm @jetbrains/junie
add_links "$HOME/.local/share/junie"
add_bin_if junie "JUNIE_MANAGED_SHIM"
add "$HOME/.junie" "$HOME/.local/share/junie" "$HOME/.local/share/junie-local"
add_key "junie-cli"
add_work "$HOME"/worktrees/*-junie-agent-wt-*
note ".junie folders and PROJECT-junie-wt folders next to your projects are kept."

run_removal "Junie"
