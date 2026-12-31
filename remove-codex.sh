#!/bin/bash
# Removes OpenAI Codex (CLI, desktop leftovers, computer-use helper).
# Leaves CodexBar alone: it is a separate app. Usage: ./remove-codex.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

# Codex's own background server is stopped by this script. Any other running
# codex is a session you should quit yourself.
codex_pids() { # codex_pids server|session
  local pid rest kind
  procs '(.*/)?codex(-exec-server|-code-mode-host|-voice-host)?' | while read -r pid rest; do
    case "$(ps -o args= -p "$pid")" in *" app-server"*) kind=server ;; *) kind=session ;; esac
    if [ "$kind" = "$1" ]; then echo "$pid"; fi
  done
}
sessions="$(codex_pids session)"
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
servers="$(codex_pids server)"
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
add "$LIB/Caches/Codex" "$LIB"/{Caches,Logs,HTTPStorages,WebKit,"Saved Application State"}/com.openai.codex*
add "$LIB"/Preferences/com.openai.codex*.plist "$LIB"/Preferences/ByHost/com.openai.codex*.plist
add "$LIB"/{Caches,HTTPStorages}/com.openai.sky.CUAService* "$LIB/Preferences/com.openai.sky.CUAService.plist" "$LIB"/Preferences/ByHost/com.openai.sky.CUAService*.plist
add "$LIB"/{"Application Scripts","Group Containers"}/2DC432GLL2.com.openai.sky.CUAService
add_undo .codex
add_edit "$FISH_CONFIG" '--wraps codex;'

DOCS="$HOME/Documents/Codex"
if [ -d "$DOCS" ]; then
  if [ -z "$(find "$DOCS" ! -type d ! -name .DS_Store 2>&1 | head -n 1)" ]; then add "$DOCS"
  else note "$DOCS has files in it, so it is kept."; fi
fi
note "CodexBar is a separate app and is kept. Run ./remove-codexbar.sh to remove it too."
if [ -d "/Applications/ChatGPT.app" ]; then note "ChatGPT.app keeps its data in the same folders as Codex, so it will be signed out. Run ./remove-chatgpt.sh to remove it too."; fi

run_removal "Codex"
