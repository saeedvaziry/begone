#!/bin/bash
# Removes Qwen Code, its login and every past session. Git worktrees with unsaved work are kept.
# Usage: ./remove-qwen.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Qwen Code" '(.*/)?qwen|.*/\.local/lib/qwen-code/.*'

add_brew qwen-code
add_npm @qwen-code/qwen-code
add_links "$HOME/.local/lib/qwen-code"
add_bin_if qwen "qwen-code"
add "$HOME/.local/lib/qwen-code"
add_bundle com.alibaba.qwen-code
add_job com.qwen.personal-worker
add_home "$HOME/.qwen" arena
add_key "qwen-code-oauth"
add_key "qwen-code-extension-integrity"
# The PATH line between these comments stays: other tools use ~/.local/bin too.
add_rc '^# Qwen Code PATH block (begin|end)$|^# Added by qwen-code installer'

run_removal "Qwen Code"
