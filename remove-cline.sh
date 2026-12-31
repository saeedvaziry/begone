#!/bin/bash
# Removes the Cline CLI and app, their logins and past sessions. Git worktrees with unsaved work are kept.
# Usage: ./remove-cline.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Cline" '(.*/)?cline|.*/Cline\.app/Contents/.*'

add_brew cline cline-app
add_npm cline
add_app_id "Cline.app" bot.cline.app
add_bundle bot.cline.app
if [ -d "$HOME/.cline" ]; then note "the Cline extension in VS Code uses ~/.cline too, so it will lose its login and history."; fi
add_home "$HOME/.cline" worktrees
if [ -d "$HOME/Documents/Cline" ]; then note "$HOME/Documents/Cline is kept: it holds rules and hooks you wrote."; fi

run_removal "Cline"
