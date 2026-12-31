#!/bin/bash
# Removes GitHub Copilot: the CLI, the app and the Xcode extension, with their logins and past sessions.
# Leaves AWS Copilot and editor plugins alone. Usage: ./remove-copilot.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "GitHub Copilot" '(.*/)?copilot|.*/GitHub Copilot( for Xcode)?\.app/Contents/.*'

add_brew copilot-cli copilot-cli@prerelease github-copilot-app github-copilot-for-xcode
add_npm @github/copilot
add_bin_if copilot "COPILOT_HOME"
add "$HOME/.copilot" "$HOME/.github-copilot-cli" "$HOME/.cache/copilot" "$HOME/.config/fish/conf.d/copilot.fish"
add "$LIB/Caches"/{copilot,github-copilot-sdk} "$LIB/Caches"/copilot-desktop-gh-* "$LIB/Caches"/github-copilot-git-*
add_key "copilot-cli"

add_app "GitHub Copilot.app" "GitHub Copilot for Xcode.app"
add_bundle com.github.githubapp com.github.CopilotForXcode
add_job com.github.CopilotForXcode.CommunicationBridge
add "$LIB/Logs/GitHubCopilot" "$LIB/Preferences/VEKTX9H2N7.group.com.github.CopilotForXcode.prefs.plist"
note "git worktrees that Copilot made next to your repos (REPO.worktrees) are kept."

run_removal "GitHub Copilot"
