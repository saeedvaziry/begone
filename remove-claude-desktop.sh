#!/bin/bash
# Removes the Claude desktop app, its data and the Sift requests cached in Brave.
# Leaves the Claude Code CLI alone. Usage: ./remove-claude-desktop.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Claude desktop" '.*/Claude\.app/Contents/.*'

add_brew claude
add_app "Claude.app"
add_bundle com.anthropic.claudefordesktop
add "$LIB/Application Support/Claude" "$LIB/Logs/Claude" "$LIB/Caches/claude-hostloop-plugins"
add "$LIB"/Services/"Claude - "*.workflow
add "$HOME/Downloads/Claude.dmg" "$HOME"/Downloads/Claude\ \([0-9]*\).dmg
add_key "Claude Safe Storage" "Claude Key"
add_ls_handler 'com\.anthropic\.claudefordesktop|^claude$'
add_auth_warning '/Applications/Claude\.app|com\.anthropic\.claudefordesktop'

diags=(/Library/Logs/DiagnosticReports/Claude_*)
if [ "${#diags[@]}" -gt 0 ]; then
  note "System diagnostic reports need sudo to delete: sudo rm -f /Library/Logs/DiagnosticReports/Claude_*"
fi
if [ -e "$HOME/.Trash/Claude.app" ] || { [ ! -e "/Applications/Claude.app" ] && [ ! -r "$HOME/.Trash" ]; }; then
  note "If Claude.app is in the Trash, empty the Trash to remove it completely."
fi

# Only the cached files that mention the Sift host, not Brave's whole cache.
BRAVE="$LIB/Caches/BraveSoftware/Brave-Browser"
if [ -d "$BRAVE" ]; then
  if pgrep -x "Brave Browser" >/dev/null; then
    note "Brave is open, so its cached Sift files are skipped. Quit Brave and run this again to remove them."
  else
    echo "Scanning Brave cache for Sift entries (this may take a few seconds)..." >&2
    while IFS= read -r f; do add "$f"; done < <(grep -a -r -l -F 's-cdn.anthropic.com' "$BRAVE" 2>/dev/null)
  fi
  note "Brave's claude.ai cookies are not touched. Delete them at brave://settings/content/all."
fi

# Your own Cowork files: asked about separately, kept by default.
if [ -d "$HOME/Claude" ]; then
  answer=""
  if [ "$DRY_RUN" = 0 ] && [ "$ASSUME_YES" = 0 ]; then
    echo "$HOME/Claude holds your own Cowork files:"; ls "$HOME/Claude"
    printf 'Delete that folder too? Type "delete" to include it, or press Enter to keep it: '
    read -r answer || answer=""; echo
  fi
  if [ "$answer" = "delete" ]; then add "$HOME/Claude"; else note "$HOME/Claude (your own Cowork files) is kept."; fi
fi

run_removal "Claude desktop"
