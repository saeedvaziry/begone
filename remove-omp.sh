#!/bin/bash
# Removes oh-my-pi (omp), its mise installation, login, and every past session.
# Usage: ./remove-omp.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "oh-my-pi (omp)" '(.*/)?omp|.*/\.omp/.*|.*/github-can1357-oh-my-pi/.*'

add_npm @oh-my-pi/pi-coding-agent
add "$HOME/.local/bin/omp"
add "$HOME/.omp" "$HOME/.config/omp" "$HOME/.cache/omp" "$HOME/.local/share/omp" "$HOME/.local/state/omp"
add "$HOME/.local/share/mise/installs/github-can1357-oh-my-pi" "$HOME/.local/share/mise/shims/omp" "$HOME/.cache/mise/github-can1357-oh-my-pi"
add "$HOME/.local/share/mise/downloads/github-can1357-oh-my-pi" "$HOME/.local/state/mise/incomplete-installs/github-can1357-oh-my-pi"
add_undo .omp
add_key "sh.omp.agent" "credential-key"
add_edit "$HOME/.config/mise/config.toml" 'github:can1357/oh-my-pi'

run_removal "oh-my-pi (omp)"
