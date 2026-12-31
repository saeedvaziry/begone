#!/bin/bash
# Removes OpenClaw (once Clawdbot and Moltbot), its gateway, logins and memory.
# Workspaces with unsaved git work are kept. Usage: ./remove-openclaw.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "OpenClaw" '.*/OpenClaw\.app/Contents/.*'

add_brew openclaw openclaw-cli
add_npm openclaw clawdbot
add_app "OpenClaw.app"
add_jobs_like ai.openclaw.
add_jobs_like com.clawdbot.
add_job com.steipete.clawdbot.gateway
add_bundle ai.openclaw.mac ai.openclaw.shared bot.molt.mac bot.molt.shared
add "$LIB/Application Support/OpenClaw" "$LIB/Caches/openclaw" "$LIB/Logs/openclaw"
for dir in "$HOME"/.openclaw "$HOME"/.openclaw-* "$HOME"/.clawdbot; do add_home "$dir" workspace worktrees; done

add_bin_if openclaw "openclaw"
if [ -d "$HOME/openclaw/.git" ]; then note "$HOME/openclaw is kept: it is a git checkout. Delete it by hand if you don't need it."; fi
add "$HOME/.config/fish/conf.d/openclaw.fish"
add_rc_path .openclaw/tools/node/bin
note_rc "OpenClaw" '^# OpenClaw Completion'

run_removal "OpenClaw"
