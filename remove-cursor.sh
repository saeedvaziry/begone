#!/bin/bash
# Removes Cursor (its app is now called Grok Build) and the cursor-agent command, with their
# settings and past chats. Git worktrees with unsaved work are kept. Usage: ./remove-cursor.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

APP_ID=com.todesktop.230313mzl4w4u92
require_quit "Cursor" '.*/(Cursor|Grok Build)\.app/Contents/.*|.*/cursor-agent/.*'

add_brew grok-build-app cursor cursor-cli
add_app_id "Cursor.app" "$APP_ID"
add_app_id "Grok Build.app" "$APP_ID"
add_bundle "$APP_ID"
add_jobs_like "$APP_ID.agent-host."
add_job com.anysphere.cursor.local-data-retention
add "$LIB"/{"Application Support",Logs}/Cursor "$LIB/Application Support/Caches/cursor-updater"
add_home "$HOME/.cursor" worktrees
add "$HOME"/.cursor-{tutor,server,agents,gh-api-forwarder} "$HOME/.config/cursor" "$HOME/.local/state/cursor"

add_links "$HOME/.local/share/cursor-agent"
add "$HOME/.local/share/cursor-agent" "$HOME/.config/cursor-agent" "$LIB/Logs/CursorAgent" "$LIB/Caches/cursor-compile-cache"
add_key "Cursor Safe Storage"
add_key "cursor-access-token"
add_key "cursor-refresh-token"
add_key "cursor-api-key"
add_rc '^ *eval "\$\(~/\.local/bin/(cursor-)?agent shell-integration [a-z]+\)" *$'

run_removal "Cursor"
