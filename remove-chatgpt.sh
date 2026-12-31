#!/bin/bash
# Removes the ChatGPT apps, including ChatGPT Classic and the Atlas browser with its
# bookmarks, history and passwords. Usage: ./remove-chatgpt.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "ChatGPT" '.*/ChatGPT( Classic| Atlas)?\.app/Contents/.*'

add_brew chatgpt chatgpt-classic chatgpt-atlas
add_job com.openai.chat-helper com.openai.atlas.update-helper
add_app "ChatGPT.app" "ChatGPT Classic.app" "ChatGPT Atlas.app"
add_bundle com.openai.chat com.openai.atlas
add "$LIB/Application Support/ChatGPT"
if [ -d "$LIB/Application Support/OpenAI/ChatGPT Atlas" ]; then
  add "$LIB/Application Support/OpenAI/ChatGPT Atlas"
  add_empty_dir "$LIB/Application Support/OpenAI"
fi
add "$LIB/Caches/ChatGPTHelper" "$LIB/HTTPStorages/ChatGPTHelper.binarycookies" "$LIB/Preferences/ChatGPTHelper.plist"

if [ -d "$LIB/Application Support/com.openai.atlas" ]; then
  note "Atlas is a browser: export any bookmarks and passwords you want to keep first."
fi
if [ -d "$LIB/Application Support/Codex" ]; then
  note "newer ChatGPT versions share their data folders with Codex. Run ./remove-codex.sh to remove those."
fi

run_removal "ChatGPT"
