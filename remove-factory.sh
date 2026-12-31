#!/bin/bash
# Removes Factory (factory.ai): the droid command, the app, their logins and past sessions.
# Git worktrees with unsaved work are kept. Usage: ./remove-factory.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Factory" '(.*/)?droid|.*/Factory\.app/Contents/.*|.*/Factory Computer Use\.app/Contents/.*' "droid daemon uninstall"

add_brew factory droid
add_npm droid @factory/cli
add_app_id "Factory.app" com.electron.factory ai.factory.desktop
add_bundle com.electron.factory ai.factory.desktop ai.factory.computeruse
add_job ai.factory.droid.daemon
add "$LIB"/{"Application Support",Caches,Logs}/Factory
add_bin_if droid ".factory"
add_home "$HOME/.factory" worktrees
add_key "Factory CLI"
note_rc "Factory" '^Host factory-'

run_removal "Factory"
