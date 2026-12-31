#!/bin/bash
# Removes Goose, Block's AI agent, its settings and past sessions.
# Leaves the goose database migration tool alone. Usage: ./remove-goose.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Goose" '.*/\.local/bin/goose|.*/Goose\.app/Contents/.*'

add_brew block-goose block-goose-cli
add_app_id "Goose.app" com.electron.goose com.block.goose
add_bundle com.electron.goose com.block.goose
add_bin_if goose "GOOSE_PROVIDER"
add "$HOME/.config/goose" "$HOME/.local/share/goose" "$HOME/.local/state/goose"
add "$LIB/Application Support/Goose" "$LIB/Application Support/Block/goose"
add_key "goose" "secrets"

run_removal "Goose"
