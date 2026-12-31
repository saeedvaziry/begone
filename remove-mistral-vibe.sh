#!/bin/bash
# Removes Mistral Vibe (the vibe command and the app), its login and past sessions.
# Git worktrees with unsaved work are kept. Usage: ./remove-mistral-vibe.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Mistral Vibe" '.*/mistral-vibe/.*'

add_brew mistral-vibe mistral-vibe-app
add_pytool mistral-vibe
add_app_id "Vibe.app" ai.mistral.lechat.desktop
add_bundle ai.mistral.lechat.desktop
add_home "$HOME/.vibe" worktrees
add_key "ai.mistral.vibe"
add_key "ai.mistral.vibe.oidc"

run_removal "Mistral Vibe"
