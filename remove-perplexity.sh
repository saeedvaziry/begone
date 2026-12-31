#!/bin/bash
# Removes Perplexity and its Comet browser with its bookmarks, history and passwords.
# Usage: ./remove-perplexity.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Perplexity" '.*/(Perplexity|Comet)\.app/Contents/.*'

add_brew perplexity comet
add_job ai.perplexity.CometUpdater.wake
add_app "Perplexity.app" "Comet.app"
add_bundle ai.perplexity.macv3 ai.perplexity.comet ai.perplexity.CometUpdater
add "$LIB"/{"Group Containers","Application Scripts"}/group.ai.perplexity.app
add "$LIB"/{"Application Support",Caches}/Comet "$LIB/Application Support/Perplexity/CometUpdater"
add_empty_dir "$LIB/Application Support/Perplexity"

if [ -d "$LIB/Application Support/Comet" ]; then
  note "Comet is a browser: export any bookmarks and passwords you want to keep first."
fi

run_removal "Perplexity"
