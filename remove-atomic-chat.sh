#!/bin/bash
# Removes Atomic Chat, its conversations and downloaded models. Usage: ./remove-atomic-chat.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Atomic Chat" '.*/Atomic Chat\.app/Contents/.*'

add_brew atomic-chat
add_app "Atomic Chat.app"
add_bundle chat.atomic.app
add "$LIB/Application Support/Atomic Chat"

run_removal "Atomic Chat"
