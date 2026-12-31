#!/bin/bash
# Removes OpenAI Codex (CLI, desktop leftovers, computer-use helper).
# Leaves CodexBar alone: it is a separate app. Usage: ./remove-codex.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

# Codex's own background server is stopped by this script. Any other running
# codex is a session you should quit yourself.
CODEX='(.*/)?codex(-exec-server|-code-mode-host|-voice-host)?|.*/Codex\.app/Contents/.*|.*/Codex Computer Use\.app/Contents/.*|(.*/)?SkyComputerUseService'
codex_pids() { # codex_pids server|session
  local pid rest args kind
  procs "$CODEX" | while read -r pid rest; do
    args="$(ps -o args= -p "$pid" 2>/dev/null)" || continue
    [ -n "$args" ] || continue
    case "$args" in *" app-server"*) kind=server ;; *) kind=session ;; esac
    if [ "$kind" = "$1" ]; then echo "$pid"; fi
  done
}
if [ "$QUIT" = 1 ]; then require_quit "Codex" "$CODEX"; fi   # --quit takes the server and the sessions
sessions=""; servers=""
if [ -z "$QUIT_REGEX" ]; then sessions="$(codex_pids session)"; servers="$(codex_pids server)"; fi
if [ -n "$sessions" ]; then
  echo "Codex is still running (process $(echo $sessions))."
  stop_unless_dry_run "Codex"
fi

stop_server() {
  local i pids; pids="$(codex_pids server)"
  [ -z "$pids" ] || kill $pids 2>/dev/null
  for i in 1 2 3 4 5; do [ -n "$(codex_pids server)" ] || return 0; sleep 1; done
  pids="$(codex_pids server)"
  [ -z "$pids" ] || kill -KILL $pids 2>/dev/null
  sleep 1; [ -z "$(codex_pids server)" ]
}
if [ -n "$servers" ]; then add_step "stop the Codex background server (process $(echo $servers))" stop_server; fi

add_brew codex codex-app
add_npm @openai/codex

add_app "Codex.app"
add_home "$HOME/.codex" worktrees
add "/private/tmp/codex-daemon-$UID"
add "$LIB/Application Support/Codex" "$LIB/Application Support/com.openai.codex.installer" "$LIB/Application Support/OpenAI/Codex"
if [ -d "$LIB/Application Support/OpenAI" ]; then
  if [ -e "$LIB/Application Support/OpenAI/Codex" ] || [ -z "$(find "$LIB/Application Support/OpenAI" -mindepth 1 -maxdepth 1 ! -name .DS_Store 2>/dev/null | head -n 1)" ]; then
    add_empty_dir "$LIB/Application Support/OpenAI"
  fi
fi
add "$LIB/Caches/Codex"
add_bundle com.openai.codex com.openai.sky.CUAService
add_undo .codex
add_key "Codex Auth" "$USER"
add_ls_handler 'com\.openai\.codex|com\.openai\.sky\.CUAService'
add_auth_warning '/Applications/Codex\.app|Codex Computer Use\.app|com\.openai\.codex|com\.openai\.sky\.CUAService'
add_edit "$FISH_CONFIG" '--wraps codex;'

DOCS="$HOME/Documents/Codex"
if [ -d "$DOCS" ]; then
  if [ -z "$(find "$DOCS" ! -type d ! -name .DS_Store 2>&1 | head -n 1)" ]; then add "$DOCS"
  else note "$DOCS has files in it, so it is kept."; fi
fi
note "CodexBar is a separate app and is kept. Run ./remove-codexbar.sh to remove it too."
if [ -d "/Applications/ChatGPT.app" ]; then note "ChatGPT.app keeps its data in the same folders as Codex, so it will be signed out. Run ./remove-chatgpt.sh to remove it too."; fi

run_removal "Codex"
