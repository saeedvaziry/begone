#!/bin/bash
# Removes Kiro (the IDE, the CLI and Kiro Crew) and Amazon Q for the command line, which Kiro CLI
# replaced, with their logins and past sessions. Usage: ./remove-kiro.sh [--dry-run]
. "$(dirname "$0")/_common.sh"

require_quit "Kiro" '.*/(Kiro|KiroCrew|Kiro CLI|Amazon Q)\.app/Contents/.*|(.*/)?(kiro-cli|kiro-cli-chat|kiro-cli-term|kiro_cli_desktop|q_desktop)'

add_brew kiro kiro-cli kirocrew
add_app "Kiro.app" "KiroCrew.app"
add_app_id "Kiro CLI.app" com.amazon.codewhisperer
add_app_id "Amazon Q.app" com.amazon.codewhisperer
add_bundle dev.kiro.desktop dev.kiro.cli com.amazon.codewhisperer com.amazon.kiro.crew
add_job com.amazon.codewhisperer.launcher
add "$LIB/Application Support"/{Kiro,kiro-cli,amazon-q,codewhisperer,kirocrew-desktop,kirocrew-electron-mac}
add "$LIB/Caches/amazon-q" "$LIB/Logs/kirocrew-desktop" "$LIB/Input Methods/CodeWhispererInputMethod.app"
add "$HOME"/.local/bin/kiro-cli{,-chat,-term} "$HOME/.config/fish/conf.d/kiro-cli-path.fish"
add "$HOME"/.kiro-{shared,server,manager} "$HOME/.kirocrew.breadcrumb" "$HOME/.config/kirocrew-desktop" "$HOME/.cache/kirocrew-desktop-updater"
add_home "$HOME/.kiro" crew/workspace

# Kiro keeps its login in the AWS CLI's folder. Take only its own files.
add "$HOME"/.aws/sso/cache/kiro-auth-token*.json "$HOME/.aws/sso/cache/kiro-connection.json"
if [ -d "$HOME/.aws/amazonq" ]; then note "$HOME/.aws/amazonq is kept: it can hold prompts and rules you wrote."; fi

add_key "kirocli:odic:token"
add_key "kirocli:external-idp:token"
add_key "kirocli:social:token"
add_key "codewhisperer:odic:token"
add_key "codewhisperer:odic:device-registration"
add_key "Kiro Safe Storage"
# The PATH line below the comment stays: other tools use ~/.local/bin too.
add_rc '^# Added by Kiro CLI$|^\[\[ "\$TERM_PROGRAM" == "kiro" \]\] && \. "\$\(kiro --locate-shell-integration-path [a-z]+\)"$'
note_rc "Amazon Q" '^# (Amazon Q|CodeWhisperer) (pre block|post block|SSH Integration)'

run_removal "Kiro and Amazon Q"
