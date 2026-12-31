#!/bin/bash
# Removes Aider and its settings. Usage: ./remove-aider.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Aider" '(.*/)?aider'

add_brew aider
add_pytool aider-chat
# Exact names, because ~/.aider-desk belongs to another program.
add "$HOME/.aider" "$HOME/.aider.conf.yml" "$HOME/.aider.model.settings.yml" "$HOME/.aider.model.metadata.json"
add "$HOME/.aider.chat.history.md" "$HOME/.aider.input.history" "$HOME"/.aider.tags.cache.v*
note ".aider files inside your projects are kept."

run_removal "Aider"
