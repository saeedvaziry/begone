#!/bin/bash
# Removes Ollama, its settings and every downloaded model. Usage: ./remove-ollama.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Ollama" '(.*/)?ollama|.*/Ollama\.app/Contents/.*'

add_brew ollama ollama-app ollama-binary
add_job com.ollama.ollama homebrew.mxcl.ollama
add_app "Ollama.app"
add_bundle com.electron.ollama
add "$LIB/Application Support/Ollama" "$LIB/Caches/ollama" "$HOME/.ollama"

run_removal "Ollama"
