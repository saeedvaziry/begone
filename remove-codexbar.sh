#!/bin/bash
# Removes CodexBar, the usage meter for AI accounts. Usage: ./remove-codexbar.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "CodexBar" '.*/CodexBar\.app/Contents/.*'

add_brew codexbar
add_app "CodexBar.app"
add_bundle com.steipete.codexbar
add "$LIB"/{"Application Support",Caches}/CodexBar "$LIB/Caches/CloudKit/com.steipete.codexbar"
add "$LIB"/HTTPStorages/codexbar "$LIB"/HTTPStorages/codexbar.binarycookies "$LIB/Preferences/codexbar.plist" "$LIB/WebKit/codexbar"
add "$LIB/Application Support/CrashReporter"/CodexBar_*.plist
add "$HOME/.codexbar" "$HOME/.config/codexbar"

run_removal "CodexBar"
