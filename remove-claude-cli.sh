#!/bin/bash
# Removes the Claude Code CLI and all its data, including every past session,
# CLAUDE.md, project memory, plans, and the skills stored only in ~/.claude.
# Quit every claude session first. Usage: ./remove-claude-cli.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Claude Code" '(.*/)?claude|.*/\.local/share/claude/.*'

add_brew claude-code claude-code@latest
add_npm @anthropic-ai/claude-code
add "$HOME/.local/bin/claude" "$HOME/.local/share/claude" "$HOME/.local/state/claude" "$HOME/.cache/claude"
add "$HOME/.claude" "$HOME"/.claude.json*
add "$HOME/.config/anthropic" "$HOME/.config/claude"
add "$HOME/Applications/Claude Code URL Handler.app"
add "$LIB/Caches/claude-cli-nodejs"
add "/private/tmp/claude-$UID" "/private/tmp/claude-host-$UID" "$TMP/_private_tmp_claude-${UID}_"*
add_undo .claude
add "$HOME"/.local/state/nvim/undo/*%.claude.json*
add_key "Claude Code-credentials" "$USER"
add_key "Claude Code-write-check" "$USER"
add_ls_handler 'com\.anthropic\.claude-code|^claude-cli$'
add_auth_warning "/tmp/claude-$UID/|com\.anthropic\.claude-code|Claude Code URL Handler\.app"
add_edit "$FISH_CONFIG" '--wraps claude;|CLAUDE_CODE_IDE_SKIP_AUTO_INSTALL'

if [ -d "$HOME/.claude/skills" ]; then
  note "skills linked from ~/.agents/skills are kept. Skills stored only in ~/.claude/skills are deleted."
fi
note "a CLAUDE_CODE_OAUTH_TOKEN you stored anywhere else (a vault, CI, another app) is not touched, and it may still work."
note ".claude folders inside your projects are kept, because they may be part of those repos."

run_removal "the Claude Code CLI"
