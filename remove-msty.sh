#!/bin/bash
# Removes Msty, its conversations and downloaded models. Usage: ./remove-msty.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Msty" '.*/Msty\.app/Contents/.*'

add_brew msty
add_app "Msty.app"
add_bundle app.msty.app
add "$LIB/Application Support/Msty" "$LIB/Logs/Msty"

run_removal "Msty"
