#!/bin/bash
# Removes T3 Code, its t3 command and its data. Git worktrees with unsaved work are kept.
# Usage: ./remove-t3code.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "T3 Code" '.*/T3 Code( \([A-Za-z]+\))?\.app/Contents/.*|.*/\.t3/(runtime|bin)/.*'

add_brew t3-code t3-code@nightly t3-code-cli
add_npm t3
add_app "T3 Code.app" "T3 Code (Alpha).app" "T3 Code (Beta).app" "T3 Code (Nightly).app"
add_bundle com.t3tools.t3code
add_job com.t3tools.t3code.service
add "$LIB/Application Support"/{t3code,t3code-v2,"T3 Code (Alpha)"} "$LIB/Caches/t3code-updater" "$TMP/t3code"
add_links "$HOME/.t3"
add_bin_if t3 ".t3/runtime"
add_home "$HOME/.t3" worktrees
add_key "t3code Safe Storage" "t3code Key"

run_removal "T3 Code"
