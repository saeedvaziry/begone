#!/bin/bash
# Removes oMLX, its settings and downloaded models. Usage: ./remove-omlx.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "oMLX" '(.*/)?omlx|.*/oMLX\.app/Contents/.*'

add_brew omlx
add_app "oMLX.app"
add_bundle app.omlx
add "$LIB/Application Support/oMLX" "$LIB/Application Support/CrashReporter"/oMLX_*.plist "$HOME/.omlx"
add_edit "$FISH_CONFIG" '^ *\$HOME/\.omlx/bin \\$'

run_removal "oMLX"
