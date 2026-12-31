#!/bin/bash
# Removes Kimi Code and the older Kimi CLI, their logins and past sessions.
# Leaves the Kimi chat app alone. Usage: ./remove-kimi.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Kimi Code" '(.*/)?(kimi|kimi-cli|kimi-legacy)|.*/\.kimi-code/bin/.*|.*/Kimi Code( [A-Za-z]+)?\.app/Contents/.*|.*/KimiCU\.app/Contents/.*'

add_brew kimi-code kimi-cli
add_npm @moonshot-ai/kimi-code
add_pytool kimi-cli kimi-code
add_links "$HOME/.kimi-code"
add_app "Kimi Code.app" "Kimi Code Preview.app" "Kimi Code Canary.app" "KimiCU.app"
add_bundle com.kimi.code.desktop
add_job ai.kimi.cu.service
add "$HOME/.kimi"
add_home "$HOME/.kimi-code" worktrees
add_key "kimi-code" "oauth/kimi-code"
add_rc '^# kimi-code$'
add_rc_path .kimi-code/bin

run_removal "Kimi Code"
