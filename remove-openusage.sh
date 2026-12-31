#!/bin/bash
# Removes OpenUsage, the usage meter for AI accounts. Usage: ./remove-openusage.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "OpenUsage" '.*/OpenUsage\.app/Contents/.*'

add_brew openusage
add_app "OpenUsage.app"
add_bundle com.robinebers.openusage
add "$LIB/Application Support/OpenUsage" "$LIB/Logs/OpenUsage" "$LIB/Caches/com.plausiblelabs.crashreporter.data/com.robinebers.openusage"
add_key "com.robinebers.openusage.icloud-sync-device-id.v1" "$USER"

run_removal "OpenUsage"
