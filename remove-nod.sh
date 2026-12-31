#!/bin/bash
# Removes Nod, n8n's personal agent, and its virtual environment. Usage: ./remove-nod.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Nod" '.*/Nod\.app/Contents/.*|.*/\.nod-desktop/.*'

add_brew nod
add_app "Nod.app"
add_bundle dev.nod.desktop
add "$LIB/Application Support/nod" "$HOME/.nod-desktop"
add_key "nod Safe Storage" "nod Key"

run_removal "Nod"
