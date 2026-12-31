#!/bin/bash
# Removes Jan, its conversations and downloaded models. Usage: ./remove-jan.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Jan" '.*/Jan\.app/Contents/.*'

add_brew jan
add_app "Jan.app"
add_bundle jan.ai.app
add "$LIB/Application Support/Jan"

run_removal "Jan"
