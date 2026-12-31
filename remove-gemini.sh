#!/bin/bash
# Removes Google's Gemini CLI and Gemini app, with their logins and past sessions.
# Leaves Antigravity's files in ~/.gemini alone. Usage: ./remove-gemini.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Gemini" '(.*/)?gemini|.*/Gemini\.app/Contents/.*'

add_brew gemini-cli google-gemini
add_npm @google/gemini-cli
add_app_id "Gemini.app" com.google.GeminiMacOS
add_bundle com.google.GeminiMacOS
add "$LIB"/{"Group Containers","Application Scripts"}/group.com.google.gemini

add "$HOME/.gemini"/{settings,oauth_creds,google_accounts,trustedFolders,keybindings,theme}.json "$HOME/.gemini"/{installation_id,integrity.key}
add "$HOME/.gemini"/{mcp-oauth-tokens,a2a-oauth-tokens,gemini-credentials,policy_integrity,extension_integrity}.json
add "$HOME/.gemini"/{commands,agents,policies,extensions,acknowledgments,tmp,history,whisper_models} "$HOME/.cache/.gemini"
for f in "$HOME/.gemini"/{GEMINI.md,skills,.env}; do
  if [ "${#PATHS[@]}" -gt 0 ] && [ -e "$f" ]; then note "$f is kept, because Antigravity can use it too. Delete it by hand if you don't need it."; fi
done
[ "${#PATHS[@]}" -eq 0 ] || add_empty_dir "$HOME/.gemini"

add_key "gemini-cli-oauth"
add_key "gemini-cli-api-key" "default-api-key"
add_key "gemini-cli-extension-integrity" "secret-key"

run_removal "Gemini"
