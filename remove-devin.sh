#!/bin/bash
# Removes Devin and Windsurf (the same app under two names) and the devin command, with their
# logins and past chats. Git worktrees with unsaved work are kept. Usage: ./remove-devin.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Devin" '(.*/)?devin|.*/(Devin|Windsurf)( - Next)?\.app/Contents/.*|.*/\.local/share/devin/.*' "devin daemon autostart disable"

add_brew devin-desktop devin-desktop@next windsurf devin-cli
add_app_id "Devin.app" com.exafunction.windsurf
add_app_id "Windsurf.app" com.exafunction.windsurf
add_bundle com.exafunction.windsurf
add "$LIB/Application Support"/{Devin,Windsurf} "$HOME"/.devin "$HOME"/.devin-{shared,server}
add_home "$HOME/.windsurf" worktrees
# Only Windsurf's part of ~/.codeium: Codeium plugins in other editors use the rest.
add "$HOME/.codeium"/windsurf{,-next,-insiders}

for link in "$HOME/.local/share"/{cognition,chisel} "$HOME/.config/cognition" "$HOME/.cache/cognition"; do
  if [ -L "$link" ]; then case "$(readlink "$link")" in *devin*) add "$link" ;; esac; fi
done
add_links "$HOME/.local/share/devin"
add_home "$HOME/.local/share/devin" cli/worktrees
add "$HOME/.config/devin" "$HOME/.cache/devin" "$HOME"/.local/share/man/man1/devin*.1
note_rc "Devin" 'BEGIN MANAGED DEVIN BLOCK'

run_removal "Devin and Windsurf"
