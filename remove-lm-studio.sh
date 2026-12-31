#!/bin/bash
# Removes LM Studio and its agent Bionic, with their chats and every downloaded model.
# Usage: ./remove-lm-studio.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "LM Studio" '.*/(LM Studio|Bionic)\.app/Contents/.*|.*/\.lmstudio/.*'

add_brew lm-studio lm-studio-bionic
add_app "LM Studio.app"
add_app_id "Bionic.app" ai.elementlabs.bionic
add_bundle ai.elementlabs.lmstudio ai.elementlabs.bionic
add "$LIB"/{"Application Support",Logs}/{"LM Studio",Bionic}

# This file says where LM Studio keeps its models. A folder you moved yourself is only reported.
POINTER="$HOME/.lmstudio-home-pointer"
if [ -f "$POINTER" ]; then
  models="$(head -n 1 "$POINTER")"
  case "$models" in "$HOME/.lmstudio"|"$HOME/.cache/lm-studio") ;; *) [ ! -d "$models" ] || note "$models is kept: you chose that folder for LM Studio. Delete it by hand to free the space." ;; esac
fi
add_links "$HOME/.lmstudio"
add "$HOME/.lmstudio" "$HOME/.cache/lm-studio" "$POINTER"
add_rc '^# Added by LM Studio CLI( tool)? \(lms\)$|^# End of LM Studio CLI section$'
add_rc_path .lmstudio/bin .cache/lm-studio/bin

run_removal "LM Studio"
