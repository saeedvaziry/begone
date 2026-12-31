#!/bin/bash
# Removes Orca (stablyai/orca), its data and what it plants in other agents.
# Git worktrees with unsaved work are kept. Usage: ./remove-orca.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Orca" '.*/Orca\.app/Contents/.*|(.*/)?orca-terminal-host'

# Plotly's Orca has the same app, cask and folder name, so check whose each one is.
if [ -d /opt/homebrew/Library/Taps/stablyai ] || [ -d /usr/local/Homebrew/Library/Taps/stablyai ]; then add_brew orca orca@rc; fi
add_app_id "Orca.app" com.stablyai.orca
if [ -e "$LIB/Application Support/orca/orca-profile-index.json" ]; then add "$LIB/Application Support/orca"; fi

add_bundle com.stablyai.orca
add_jobs_like com.stablyai.orca.
add "$LIB/Caches/orca-imessage" "$HOME/.orca" "$HOME/.agents"/.orca-skill-{backups,digests}
add_key "orca Safe Storage" "orca Key"
add_key "orca-headless-secret-store"

add_work "$HOME/orca/workspaces"
if [ -d "$HOME/orca/projects" ]; then note "$HOME/orca/projects is kept: those are your projects."; fi
add_empty_dir "$HOME/orca"

add "$HOME/.codex/orca-agent-status.config.toml" "$HOME/.config/amp/plugins/orca-agent-status.ts"
add "$HOME/.grok/hooks/orca-status.json" "$HOME/.copilot/hooks/orca.json" "$HOME/.kiro/hooks/orca-agent-status.json" "$HOME/.hermes/plugins/orca-status"
add "$HOME/.config/opencode/plugins"/orca-opencode{,2}-status{.js,-tui}
add "$HOME"/.{pi,omp,prime}/agent/extensions/orca-{titlebar-spinner,prefill,agent-status}.ts
add "$HOME"/.{agents,claude,codex}/skills/orca-{cli,computer-use,emulator,emulator-android,jira,linear,per-workspace-env,plugin-authoring}
note_hooks "Orca" '\.orca/agent-hooks/|orca-managed-|BEGIN ORCA '

run_removal "Orca"
