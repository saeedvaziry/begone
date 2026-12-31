#!/bin/bash
# Removes the pi coding agent, its login and every past session.
# Usage: ./remove-pi.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "pi" '(.*/)?pi|.*/\.pi/agent/.*'

# Only remove the command if it really is this pi.
if [ -L "$HOME/.local/bin/pi" ]; then
  case "$(readlink "$HOME/.local/bin/pi")" in *.pi/agent/*) add "$HOME/.local/bin/pi" ;; esac
fi
add_brew pi-coding-agent
add_npm @earendil-works/pi-coding-agent @mariozechner/pi-coding-agent
add "$HOME/.pi"
add_undo .pi

if [ -e "$HOME/.omp" ] || [ -e "$HOME/.local/bin/omp" ] || [ -d "$HOME/.local/share/mise/installs/github-can1357-oh-my-pi" ]; then
  note "oh-my-pi (omp) is installed separately; run ./remove-omp.sh to remove it too."
fi

run_removal "pi"
