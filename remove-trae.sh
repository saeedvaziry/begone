#!/bin/bash
# Removes Trae, ByteDance's AI editor, its settings and past chats. Usage: ./remove-trae.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Trae" '.*/Trae( CN)?\.app/Contents/.*'

add_brew trae trae-cn
add_app "Trae.app" "Trae CN.app"
add_bundle com.trae.app com.trae.ShipIt cn.trae.app cn.trae.ShipIt
add "$LIB/Application Support"/{Trae,"Trae CN"} "$HOME"/.trae "$HOME"/.trae-{server,cn}

run_removal "Trae"
