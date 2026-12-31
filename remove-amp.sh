#!/bin/bash
# Removes Amp (ampcode.com): the CLI and the app, their login, settings and plugins.
# Leaves the amp text editor alone. Usage: ./remove-amp.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Amp" '(.*/)?amp|.*/Amp\.app/Contents/.*'

add_brew ampcode amp-app
add_npm @ampcode/cli @sourcegraph/amp
add_links "$HOME/.amp"
add "$HOME/.amp" "$HOME/.config/amp" "$HOME/.local/share/amp" "$HOME/.cache/amp"
add_app_id "Amp.app" com.ampcode.amp.macos
add_bundle com.ampcode.amp.macos
add_key "com.ampcode.amp.push-installation"
# The PATH line below this comment stays: other tools use ~/.local/bin too.
add_rc '^# Amp CLI$'

run_removal "Amp"
