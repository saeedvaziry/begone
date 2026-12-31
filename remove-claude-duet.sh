#!/bin/bash
# Removes Claude Duet, Anthropic's desktop agent. Usage: ./remove-claude-duet.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Claude Duet" '.*/Claude Duet\.app/Contents/.*'

add_brew claude-duet
add_app "Claude Duet.app"
add_bundle com.anthropic.aibo.macOS

run_removal "Claude Duet"
