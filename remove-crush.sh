#!/bin/bash
# Removes Crush, Charm's coding agent, its settings and past sessions. Usage: ./remove-crush.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Crush" '(.*/)?crush'

add_brew crush
add_npm @charmland/crush
add "$HOME/.config/crush" "$HOME/.local/share/crush" "$HOME/.cache/crush" "$HOME/.crush" "/private/tmp/crush-$UID"
note ".crush folders inside your projects are kept."

run_removal "Crush"
