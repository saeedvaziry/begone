# Shared by the remove-*.sh scripts. Not meant to be run on its own.
# Each script lists what to remove, then calls run_removal, which shows the
# list, asks for a typed "yes", removes everything and checks the result.
# Everything that isn't there is ignored, so list every known location.

set -u
shopt -s nullglob
export PATH="/usr/bin:/bin:/usr/sbin:/sbin:/opt/homebrew/bin:/usr/local/bin"
export HOMEBREW_NO_AUTO_UPDATE=1 PYTHONDONTWRITEBYTECODE=1

die() { echo "Error: $*" >&2; exit 1; }

DRY_RUN=0; ASSUME_YES=0; QUIT=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --yes) ASSUME_YES=1 ;;
    --quit) QUIT=1 ;;
    *) echo "Usage: $0 [--dry-run] [--quit] [--yes]"; exit 2 ;;
  esac
done
[ "$EUID" -ne 0 ] || die "run this as yourself, not with sudo"
[ -n "${HOME:-}" ] && [ -d "$HOME" ] || die "HOME is not set"

LIB="$HOME/Library"
TMP="$(getconf DARWIN_USER_TEMP_DIR)"; TMP="${TMP%/}"
CACHE="$(getconf DARWIN_USER_CACHE_DIR)"; CACHE="${CACHE%/}"
FISH_CONFIG="$HOME/.config/fish/config.fish"
LSREG="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
EXIT_RUNNING=3                              # the tool is open, so nothing was deleted
NOTHING_LEFT="Nothing left to remove for"   # remove-all.sh looks for this line

PATHS=(); EMPTY_DIRS=(); KEY_SERVICES=(); KEY_ACCOUNTS=(); EDIT_FILES=(); EDIT_PATTERNS=()
AUTH_WARN_KEYS=(); LS_PATTERNS=(); LS_MATCHES=()
STEP_NAMES=(); STEP_FUNCS=(); STEP_ARGS=(); NOTES=(); QUIT_NAME=""; QUIT_REGEX=""

_check_safe_path() {
  local p="$1"
  case "$p" in */|*/..|*/../*|*/.) die "refusing unsafe path: $p" ;; esac
  case "$p" in
    "$LIB"|"$TMP"|"$CACHE"|"$HOME"/.config|"$HOME"/.cache|"$HOME"/.local|"$HOME"/.local/bin|"$HOME"/.local/share|"$HOME"/.local/state|\
    "$HOME"/.agents|"$HOME"/.agents/skills|"$HOME"/.ssh|"$HOME"/Applications|"$HOME"/Desktop|"$HOME"/Documents|"$HOME"/Downloads)
      die "refusing shared folder: $p" ;;
  esac
  [ "${p%/*}" != "$LIB" ] || die "refusing shared folder: $p"
  case "$p" in
    "$HOME"/?*|/Applications/?*|/private/tmp/?*|"$TMP"/?*|"$CACHE"/?*) ;;
    /usr/local/bin/?*) [ -L "$p" ] || die "refusing to remove a program that isn't a link: $p" ;;
    *) die "refusing path outside the expected folders: $p" ;;
  esac
}

# add PATH...: remove these files or folders. Missing ones are ignored.
add() {
  local p i dup
  for p in "$@"; do
    [ -e "$p" ] || [ -L "$p" ] || continue
    _check_safe_path "$p"
    dup=0
    for ((i=0; i<${#PATHS[@]}; i++)); do
      if [ "${PATHS[i]}" = "$p" ]; then dup=1; break; fi
    done
    [ "$dup" = 0 ] && PATHS+=("$p")
  done
}

# add_empty_dir DIR...: remove a folder after deletions only if nothing (except .DS_Store) remains.
add_empty_dir() {
  local p
  for p in "$@"; do
    [ -d "$p" ] && [ ! -L "$p" ] || continue
    _check_safe_path "$p"
    EMPTY_DIRS+=("$p")
  done
}

key_exists() { security find-generic-password -s "$1" ${2:+-a "$2"} >/dev/null 2>&1; }

# add_key SERVICE [ACCOUNT]: remove one keychain item, or every account of a service only this tool uses.
add_key() { if key_exists "$1" "${2:-}"; then KEY_SERVICES+=("$1"); KEY_ACCOUNTS+=("${2:-}"); fi; }

# add_edit FILE REGEX: remove matching lines from a config file safely (atomic replace, no .bak leftovers).
add_edit() {
  if [ -f "$1" ] && grep -qE -e "$2" "$1"; then
    EDIT_FILES+=("$(readlink -f "$1")"); EDIT_PATTERNS+=("$2")   # a linked dotfile stays a link
    if [ "$1" = "$FISH_CONFIG" ] && [ -e "$HOME/.cache/fish/env-for-zsh" ]; then
      add "$HOME/.cache/fish/env-for-zsh"
    fi
  fi
}

# add_rc REGEX: the same, in every shell startup file.
add_rc() {
  local f
  for f in "$FISH_CONFIG" "$HOME"/.config/fish/conf.d/*.fish "$HOME"/.zshrc "$HOME"/.zprofile "$HOME"/.zshenv \
           "$HOME"/.bashrc "$HOME"/.bash_profile "$HOME"/.profile; do
    add_edit "$f" "$1"
  done
}

# add_rc_path FOLDER...: remove PATH lines that add only this folder, e.g. '.kilo/bin'.
# A line that also adds something else stays: a missing folder in PATH is harmless.
add_rc_path() {
  local dir q="[\"']?"
  for dir in "$@"; do
    dir="[^\"' :]*/${dir//./\\.}"
    add_rc "^ *(export )?PATH=$q($dir:\\\$PATH|\\\$PATH:$dir)$q *\$|^ *fish_add_path( -[a-zA-Z-]+)* $q$dir$q *\$|^ *set -gx PATH ($q$dir$q \\\$PATH|\\\$PATH $q$dir$q) *\$"
  done
}

# add_step DESCRIPTION FUNCTION [ARG]: run a function before anything is deleted.
add_step() { STEP_NAMES+=("$1"); STEP_FUNCS+=("$2"); STEP_ARGS+=("${3:-}"); }

# add_auth_warning REGEX: remove matching keys from com.apple.universalaccessAuthWarning.
add_auth_warning() {
  command -v python3 >/dev/null 2>&1 || return 0
  local k i dup
  while IFS= read -r k; do
    [ -n "$k" ] || continue
    dup=0
    for ((i=0; i<${#AUTH_WARN_KEYS[@]}; i++)); do
      if [ "${AUTH_WARN_KEYS[i]}" = "$k" ]; then dup=1; break; fi
    done
    [ "$dup" = 0 ] && AUTH_WARN_KEYS+=("$k")
  done < <(defaults export com.apple.universalaccessAuthWarning - 2>/dev/null | python3 -c '
import plistlib, re, sys
data = sys.stdin.buffer.read()
if not data: sys.exit(0)
rx = re.compile(sys.argv[1])
for k in sorted(plistlib.loads(data).keys()):
    if rx.search(k): print(k)
' "$1" 2>/dev/null)
}

# add_ls_handler REGEX: remove matching LaunchServices URL/type handlers.
add_ls_handler() {
  command -v python3 >/dev/null 2>&1 || return 0
  local line found=0
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    LS_MATCHES+=("$line")
    found=1
  done < <(defaults export com.apple.LaunchServices/com.apple.launchservices.secure - 2>/dev/null | python3 -c '
import plistlib, re, sys
data = sys.stdin.buffer.read()
if not data: sys.exit(0)
rx = re.compile(sys.argv[1], re.I)
for h in plistlib.loads(data).get("LSHandlers", []):
    vals = [str(h.get(k, "")) for k in ("LSHandlerRoleAll", "LSHandlerRoleViewer", "LSHandlerRoleEditor", "LSHandlerURLScheme", "LSHandlerContentType")]
    if any(v and rx.search(v) for v in vals):
        scheme = h.get("LSHandlerURLScheme") or h.get("LSHandlerContentType") or "?"
        role = h.get("LSHandlerRoleAll") or h.get("LSHandlerRoleViewer") or h.get("LSHandlerRoleEditor") or "?"
        print(f"{scheme} -> {role}")
' "$1" 2>/dev/null)
  [ "$found" = 1 ] && LS_PATTERNS+=("$1")
}

note() { NOTES+=("$1"); }

# note_hooks NAME REGEX: warn when other agents' settings still call this tool.
# They hold your own settings too, so they are not edited here.
note_hooks() {
  local f
  for f in "$HOME"/.claude/settings.json "$HOME"/.codex/{hooks.json,config.toml} "$HOME"/.gemini/{settings.json,config/hooks.json} \
           "$HOME"/.cursor/{hooks.json,mcp.json} "$HOME"/.factory/{settings.json,hooks.json} "$HOME"/.qwen/settings.json \
           "$HOME"/.kimi-code/config.toml "$HOME"/.vibe/hooks.toml "$HOME"/.config/devin/config.json "$HOME"/.config/opencode/{tui,opencode}.json; do
    if grep -qE -e "$2" "$f" 2>/dev/null; then note "$f still has hooks or entries from $1. Delete them by hand if you keep that agent."; fi
  done
}

# note_rc NAME REGEX: warn about blocks in shell or ssh startup files that are not safe to cut line by line.
note_rc() {
  local f
  for f in "$FISH_CONFIG" "$HOME"/.{zshrc,zprofile,zshenv,bashrc,bash_profile,bash_login,profile} "$HOME/.ssh/config"; do
    if grep -qE -e "$2" "$f" 2>/dev/null; then note "$f still has a block from $1. Delete it by hand."; fi
  done
}

# ── Where macOS apps and package managers put things ──────────

# add_bin_if NAME TEXT: remove ~/.local/bin/NAME only if TEXT is in it, for names other programs use too.
add_bin_if() {
  local f="$HOME/.local/bin/$1"
  if [ -f "$f" ] && grep -qaF -e "$2" "$f"; then add "$f"; fi
}

# add_links DIR...: remove commands in the bin folders that are links into DIR.
# Going by the target, not the name, keeps other programs with the same name safe.
add_links() {
  local dir link target base
  while IFS=$'\t' read -r link target; do
    base="${link%/*}"
    while [ "${target#../}" != "$target" ]; do target="${target#../}"; base="${base%/*}"; done
    case "$target" in /*) ;; *) target="$base/$target" ;; esac
    for dir in "$@"; do
      case "$target" in "$dir"|"$dir"/*) ;; *) continue ;; esac
      if [ -w "${link%/*}" ]; then add "$link"
      else note "$link belongs to root. Remove it with: sudo rm '$link'"; fi
    done
  done < <(find "$HOME/.local/bin" "$HOME/bin" /usr/local/bin -maxdepth 1 -type l -exec stat -f '%N%t%Y' {} + 2>/dev/null)
}

# add_app NAME.app...: remove an app and the commands that point into it.
add_app() {
  local app dir
  for app in "$@"; do
    for dir in /Applications "$HOME/Applications"; do add "$dir/$app"; done
    add_links "/Applications/$app" "$HOME/Applications/$app"
  done
}

# add_app_id NAME.app ID...: the same, only if the app has one of these bundle ids.
add_app_id() {
  local app="$1" dir id; shift
  for dir in /Applications "$HOME/Applications"; do
    [ -d "$dir/$app" ] || continue
    for id in "$@"; do
      if [ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$dir/$app/Contents/Info.plist" 2>/dev/null)" = "$id" ]; then
        add "$dir/$app"; add_links "$dir/$app"
      fi
    done
  done
}

# add_bundle ID...: remove everything macOS files under a bundle id, and its background jobs.
add_bundle() {
  local id kind
  for id in "$@"; do
    for kind in "Application Support" "Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments" \
                Caches Logs HTTPStorages WebKit "Saved Application State" Containers Preferences Preferences/ByHost; do
      add "$LIB/$kind/$id" "$LIB/$kind/$id".*
    done
    for kind in "Group Containers" "Application Scripts"; do
      add "$LIB/$kind/$id" "$LIB/$kind/$id".* "$LIB/$kind"/*."$id" "$LIB/$kind"/*."$id".*
    done
    add "$CACHE/$id" "$CACHE/$id".*
    add_job "$id" "$id.ShipIt"
  done
}

# add_undo NAME...: remove Neovim undo files of anything edited inside a folder called NAME.
add_undo() {
  local name
  for name in "$@"; do add "$HOME"/.local/state/nvim/undo/*%"$name"%*; done
}

_stop_job() {
  launchctl bootout "gui/$UID/$1" 2>/dev/null || launchctl remove "$1" 2>/dev/null
  ! launchctl print "gui/$UID/$1" >/dev/null 2>&1
}
# add_job LABEL...: unregister a launchd job and remove its plist.
add_job() {
  local label
  for label in "$@"; do
    if launchctl print "gui/$UID/$label" >/dev/null 2>&1; then add_step "unregister the background job $label" _stop_job "$label"; fi
    add "$LIB/LaunchAgents/$label.plist"
  done
}

# add_jobs_like PREFIX: the same for every job whose label starts with PREFIX.
add_jobs_like() {
  local label
  while IFS= read -r label; do add_job "$label"; done < <(launchctl list 2>/dev/null | awk -v p="$1" 'index($3, p) == 1 { print $3 }')
  add "$LIB/LaunchAgents/$1"*.plist
}

_brew_cask() { brew uninstall --cask "$1"; }
_brew_formula() { brew uninstall --formula "$1"; }
# add_brew TOKEN...: uninstall Homebrew casks or formulae, and their cached downloads.
add_brew() {
  local token root f
  for token in "$@"; do
    for root in /opt/homebrew /usr/local; do
      if [ -d "$root/Caskroom/$token" ]; then add_step "brew uninstall --cask $token" _brew_cask "$token"; fi
      if [ -d "$root/Cellar/$token" ]; then add_step "brew uninstall --formula $token" _brew_formula "$token"; fi
    done
    for f in "$LIB/Caches/Homebrew/Cask/$token"--* "$LIB/Caches/Homebrew/$token"--*; do
      [ ! -L "$f" ] || add "$LIB/Caches/Homebrew/downloads/$(basename "$(readlink "$f")")"
      add "$f"
    done
  done
}

_npm_remove() { # PREFIX/lib/node_modules/PACKAGE
  local prefix="${1%%/lib/node_modules/*}" npm
  npm="$prefix/bin/npm"; [ -x "$npm" ] || npm="npm"
  PATH="$prefix/bin:$PATH" "$npm" uninstall -g --prefix "$prefix" "${1#*/lib/node_modules/}" >/dev/null
  case "$prefix" in */mise/installs/*) mise reshim ;; esac
  [ ! -e "$1" ]
}
_bun_remove() {
  PATH="$HOME/.bun/bin:$HOME/.local/share/mise/shims:$PATH" bun remove -g "$1" >/dev/null
  [ ! -e "$HOME/.bun/install/global/node_modules/$1" ]
}
_pnpm_remove() { PNPM_HOME="$LIB/pnpm" PATH="$LIB/pnpm:$HOME/.local/share/mise/shims:$PATH" pnpm remove -g "$1" >/dev/null; }
# add_npm PACKAGE...: uninstall global npm, bun or pnpm packages, for every Node version.
add_npm() {
  local pkg prefix dir
  for pkg in "$@"; do
    for prefix in /opt/homebrew /usr/local "$HOME/.local" "$HOME/.npm-global" "$HOME"/.nvm/versions/node/* \
                  "$HOME"/.local/share/mise/installs/node/* "$HOME"/.asdf/installs/nodejs/* \
                  "$HOME"/.local/share/fnm/node-versions/*/installation "$LIB/Application Support"/fnm/node-versions/*/installation; do
      dir="$prefix/lib/node_modules/$pkg"
      [ -e "$dir" ] && [ ! -L "$prefix" ] || continue
      add_step "npm uninstall -g $pkg (in $prefix)" _npm_remove "$dir"
    done
    if [ -e "$HOME/.bun/install/global/node_modules/$pkg" ]; then add_step "bun remove -g $pkg" _bun_remove "$pkg"; fi
    for dir in "$LIB"/pnpm/global/*/node_modules/"$pkg"; do add_step "pnpm remove -g $pkg" _pnpm_remove "$pkg"; done
  done
}

# add_pytool PACKAGE...: remove Python tools installed with uv or pipx.
add_pytool() {
  local pkg dir
  for pkg in "$@"; do
    for dir in "$HOME/.local/share/uv/tools/$pkg" "$HOME/.local/pipx/venvs/$pkg" "$HOME/.local/share/pipx/venvs/$pkg"; do
      add "$dir"; add_links "$dir"
    done
  done
}

# ── Your own work ─────────────────────────────────────────────

_git() { git -c core.fsmonitor=false "$@" 2>/dev/null; }

# unsaved_work DIR: names the first git checkout under DIR that would lose something.
unsaved_work() {
  local dotgit repo out
  [ -n "$(find "$1" -name .git -prune -print -quit 2>/dev/null)" ] || return 0
  _git --version >/dev/null || { echo "it has git checkouts and git isn't available to check them"; return; }
  while IFS= read -r dotgit; do
    repo="$(dirname "$dotgit")"
    if ! out="$(_git -C "$repo" status --porcelain)"; then echo "git can't read $repo"; return; fi
    if [ -n "$out" ]; then echo "$repo has uncommitted changes"; return; fi
    if [ -d "$dotgit" ]; then      # a clone: its commits exist only here until they are pushed
      out="$(_git -C "$repo" log --oneline -n 1 HEAD --branches --not --remotes)"
      if [ -n "$out" ] || [ -n "$(_git -C "$repo" stash list)" ]; then echo "$repo has commits or stashes that were never pushed"; return; fi
    elif [ -z "$(_git -C "$repo" for-each-ref --count=1 --contains HEAD refs/heads refs/remotes)" ]; then
      echo "$repo has commits that are on no branch"; return
    fi
  done < <(find "$1" -name node_modules -prune -o -name .git -prune -print 2>/dev/null)
}

_worktree_remove() {
  local main; main="$(_git -C "$1" rev-parse --path-format=absolute --git-common-dir)" || return 1
  _git --git-dir="$main" worktree remove --force --force "$1"
}

# add_work DIR...: remove a folder that can hold your code, unless something in it
# is uncommitted or unpushed. Returns 1 if a folder is kept.
add_work() {
  local dir why dotgit kept=0
  for dir in "$@"; do
    [ -d "$dir" ] || continue
    why="$(unsaved_work "$dir")"
    if [ -n "$why" ]; then note "$dir is kept: $why."; kept=1; continue; fi
    while IFS= read -r dotgit; do
      add_step "git worktree remove $(dirname "$dotgit")" _worktree_remove "$(dirname "$dotgit")"
    done < <(find "$dir" -name node_modules -prune -o -name .git -type f -prune -print 2>/dev/null)
    add "$dir"
  done
  return "$kept"
}

# add_home DIR SUB...: remove DIR. If a SUB in it holds unsaved work, keep that SUB.
add_home() {
  local dir="$1" sub kept="/" child; shift
  for sub in "$@"; do add_work "$dir/$sub" || kept="$kept${sub%%/*}/"; done
  if [ "$kept" = "/" ]; then add "$dir"; return; fi
  for child in "$dir"/* "$dir"/.[!.]* "$dir"/..?*; do
    case "$kept" in */"${child##*/}"/*) ;; *) add "$child" ;; esac
  done
}

# ── Running programs ──────────────────────────────────────────

# procs REGEX: "pid program" for each running program whose path matches.
procs() { ps -axo pid=,comm= | grep -E -e "^ *[0-9]+ ($1)\$"; }

# script_procs REGEX: the same for scripts that show up as node, bun or python.
script_procs() { ps -axo pid=,args= | grep -E -e "^ *[0-9]+ ([^ ]*/)?(node|bun|deno|[Pp]ython[0-9.]*)( -[^ ]+)* ($1)( |\$)" | cut -c1-160; }

# exact_procs REGEX: only your own processes, and for scripts only if the script itself matches.
# The two above may match too much, which is fine for a warning but not for killing.
exact_procs() {
  { ps -xo pid=,comm= | sed 's/^ *//'
    ps -xo pid=,args= | awk '$2 ~ /(^|\/)(node|bun|deno|[Pp]ython[0-9.]*)$/ { i = 3; while ($i ~ /^-/) i++; print $1, $i }'
  } | grep -E -e "^[0-9]+ ($1)\$"
}

# inside_of REGEX: true if this script was started from a matching program.
inside_of() {
  local pid=$$ found; found="$(procs "$1"; script_procs "$1")"
  while [ "${pid:-0}" -gt 1 ]; do
    if printf '%s\n' "$found" | grep -qE "^ *$pid "; then return 0; fi
    pid="$(ps -o ppid= -p "$pid" | tr -d ' ')"
  done
  return 1
}

# quit_program: ask QUIT_REGEX's processes to quit, then force the ones still there after 5 seconds.
quit_program() {
  local signal i pids
  for signal in TERM KILL; do
    if inside_of "$QUIT_REGEX"; then return 1; fi
    pids="$(exact_procs "$QUIT_REGEX" | awk '{ print $1 }')"
    # shellcheck disable=SC2086  # one word per process id
    [ -z "$pids" ] || kill -s "$signal" $pids 2>/dev/null
    for i in 1 2 3 4 5; do
      [ -n "$(procs "$QUIT_REGEX"; script_procs "$QUIT_REGEX")" ] || return 0
      sleep 1
    done
  done
  return 1
}

# require_quit NAME REGEX [HOW]: stop here if the program is still running, or plan to quit it with --quit.
require_quit() {
  local found exact pid rest unsure=""; found="$(procs "$2"; script_procs "$2")"
  [ -n "$found" ] || return 0
  if [ "$QUIT" = 1 ]; then
    if inside_of "$2"; then
      echo "This script is running inside $1, so it can't quit it. Run it from another terminal."
    else
      exact="$(exact_procs "$2")"
      while read -r pid rest; do
        if ! printf '%s\n' "$exact" | grep -q "^$pid " && ps -p "$pid" >/dev/null; then unsure=1; fi
      done < <(printf '%s\n' "$found")
      if [ -z "$unsure" ]; then QUIT_NAME="$1"; QUIT_REGEX="$2"; return 0; fi
      echo "Some of these may not be $1, or belong to another user, so --quit leaves them alone."
    fi
  fi
  echo "$1 is still running:"; echo "$found"
  [ -z "${3:-}" ] || echo "To stop it: $3"
  stop_unless_dry_run "$1"
}
stop_unless_dry_run() {
  if [ "$DRY_RUN" = 1 ]; then echo "(A real run would stop here until you quit it.)"; echo; return 0; fi
  local hint=""; [ "$QUIT" = 1 ] || hint=" (or add --quit)"
  echo "Error: quit $1, then run this again$hint" >&2; exit "$EXIT_RUNNING"
}

# confirm: ask for a typed "yes", unless --yes was given.
confirm() {
  local answer
  [ "$ASSUME_YES" = 0 ] || return 0
  echo; printf 'This cannot be undone. Type "yes" to continue: '
  read -r answer || answer=""
  [ "$answer" = "yes" ] || { echo "Cancelled. Nothing was changed."; exit 1; }
}

forget_prefs() {
  local name; name="$(basename "$1" .plist)"
  case "$1" in
    "$LIB"/Preferences/ByHost/*.plist) defaults -currentHost delete "${name%.*}" >/dev/null 2>&1 ;;
    "$LIB"/Preferences/*.plist) defaults delete "$name" >/dev/null 2>&1 ;;
  esac
}

forget_app() {
  if [[ "$1" == *.app ]] && [ -d "$1" ] && [ -x "$LSREG" ]; then
    "$LSREG" -u "$1" >/dev/null 2>&1 || true
  fi
}

run_removal() {
  local title="$1" i n tmp rc out tries touched_services=0 failed=0
  n=$(( ${#PATHS[@]} + ${#EMPTY_DIRS[@]} + ${#KEY_SERVICES[@]} + ${#EDIT_FILES[@]} + ${#AUTH_WARN_KEYS[@]} + ${#LS_MATCHES[@]} + ${#STEP_NAMES[@]} ))
  if [ "$n" -eq 0 ]; then
    echo "$NOTHING_LEFT $title."
  else
    echo "This will permanently remove $title:"
    [ -z "$QUIT_REGEX" ] || exact_procs "$QUIT_REGEX" | sort -un | sed 's/^/  quit      /'
    for ((i=0; i<${#STEP_NAMES[@]}; i++)); do echo "  step      ${STEP_NAMES[i]}"; done
    for ((i=0; i<${#KEY_SERVICES[@]}; i++)); do echo "  keychain  ${KEY_SERVICES[i]} (${KEY_ACCOUNTS[i]:-every account})"; done
    if [ "${#AUTH_WARN_KEYS[@]}" -gt 0 ]; then
      echo "  defaults  com.apple.universalaccessAuthWarning"
      for ((i=0; i<${#AUTH_WARN_KEYS[@]}; i++)); do echo "              - ${AUTH_WARN_KEYS[i]}"; done
    fi
    if [ "${#LS_MATCHES[@]}" -gt 0 ]; then
      echo "  handlers  LaunchServices"
      for ((i=0; i<${#LS_MATCHES[@]}; i++)); do echo "              - ${LS_MATCHES[i]}"; done
    fi
    for ((i=0; i<${#EDIT_FILES[@]}; i++)); do
      echo "  lines in  ${EDIT_FILES[i]}"
      grep -E -e "${EDIT_PATTERNS[i]}" "${EDIT_FILES[i]}" | sed 's/^ */              - /'
    done
    for ((i=0; i<${#PATHS[@]}; i++)); do
      if out="$(du -sh "${PATHS[i]}" 2>/dev/null)" && [ -n "$out" ]; then
        printf '  delete  %s\n' "$out"
      else
        printf '  delete  ?\t%s\n' "${PATHS[i]}"
      fi
    done
    for ((i=0; i<${#EMPTY_DIRS[@]}; i++)); do echo "  rmdir?    ${EMPTY_DIRS[i]} (if empty)"; done
  fi
  for ((i=0; i<${#NOTES[@]}; i++)); do echo "Note: ${NOTES[i]}"; done
  [ "$n" -gt 0 ] || return 0
  if [ "$DRY_RUN" = 1 ]; then echo "Dry run: nothing was changed."; return 0; fi

  confirm
  # Background jobs go first, or they would start the program again.
  for ((i=0; i<${#STEP_FUNCS[@]}; i++)); do
    [ "${STEP_FUNCS[i]}" = _stop_job ] || continue
    _stop_job "${STEP_ARGS[i]}" || { echo "FAILED: ${STEP_NAMES[i]}"; failed=1; }
  done
  if [ -n "$QUIT_REGEX" ]; then
    echo "Quitting $QUIT_NAME..."
    quit_program || { echo "Error: could not quit $QUIT_NAME, so nothing was deleted" >&2; exit "$EXIT_RUNNING"; }
  fi
  for ((i=0; i<${#STEP_FUNCS[@]}; i++)); do
    [ "${STEP_FUNCS[i]}" != _stop_job ] || continue
    "${STEP_FUNCS[i]}" "${STEP_ARGS[i]}" || { echo "FAILED: ${STEP_NAMES[i]}"; failed=1; }
  done
  for ((i=0; i<${#KEY_SERVICES[@]}; i++)); do
    tries=0
    while key_exists "${KEY_SERVICES[i]}" "${KEY_ACCOUNTS[i]}" && [ "$tries" -lt 20 ]; do
      security delete-generic-password -s "${KEY_SERVICES[i]}" ${KEY_ACCOUNTS[i]:+-a "${KEY_ACCOUNTS[i]}"} >/dev/null 2>&1 || break
      tries=$((tries + 1))
    done
    if key_exists "${KEY_SERVICES[i]}" "${KEY_ACCOUNTS[i]}"; then echo "STILL THERE: keychain item ${KEY_SERVICES[i]}"; failed=1; fi
  done
  if [ "${#AUTH_WARN_KEYS[@]}" -gt 0 ]; then
    if defaults export com.apple.universalaccessAuthWarning - 2>/dev/null | python3 -c '
import plistlib, sys
d = plistlib.loads(sys.stdin.buffer.read())
for k in sys.argv[1:]: d.pop(k, None)
sys.stdout.buffer.write(plistlib.dumps(d))
' "${AUTH_WARN_KEYS[@]}" | defaults import com.apple.universalaccessAuthWarning -; then
      echo "Cleaned com.apple.universalaccessAuthWarning"
    else
      echo "FAILED: could not update com.apple.universalaccessAuthWarning"; failed=1
    fi
  fi
  if [ "${#LS_PATTERNS[@]}" -gt 0 ]; then
    if defaults export com.apple.LaunchServices/com.apple.launchservices.secure - 2>/dev/null | python3 -c '
import plistlib, re, sys
d = plistlib.loads(sys.stdin.buffer.read())
rxs = [re.compile(p, re.I) for p in sys.argv[1:]]
def match(h):
    vals = [str(h.get(k, "")) for k in ("LSHandlerRoleAll", "LSHandlerRoleViewer", "LSHandlerRoleEditor", "LSHandlerURLScheme", "LSHandlerContentType")]
    return any(v and rx.search(v) for v in vals for rx in rxs)
d["LSHandlers"] = [h for h in d.get("LSHandlers", []) if not match(h)]
sys.stdout.buffer.write(plistlib.dumps(d))
' "${LS_PATTERNS[@]}" | defaults import com.apple.LaunchServices/com.apple.launchservices.secure -; then
      echo "Cleaned LaunchServices URL handlers"
    else
      echo "FAILED: could not update LaunchServices URL handlers"; failed=1
    fi
  fi
  for ((i=0; i<${#EDIT_FILES[@]}; i++)); do
    tmp="$(mktemp "${EDIT_FILES[i]}.tmp.XXXXXX")" || tmp=""
    if [ -n "$tmp" ] && cp -p "${EDIT_FILES[i]}" "$tmp"; then
      grep -vE -e "${EDIT_PATTERNS[i]}" "${EDIT_FILES[i]}" > "$tmp"
      rc=$?
      if [ "$rc" -gt 1 ]; then
        rm -f "$tmp"
        echo "FAILED: could not filter ${EDIT_FILES[i]}"; failed=1
      elif [[ "${EDIT_FILES[i]}" == *.fish ]] && command -v fish >/dev/null 2>&1 && ! fish -n "$tmp" >/dev/null 2>&1; then
        rm -f "$tmp"
        echo "FAILED: editing ${EDIT_FILES[i]} would break fish syntax, so it was not changed"; failed=1
      elif mv -f "$tmp" "${EDIT_FILES[i]}"; then
        echo "Edited ${EDIT_FILES[i]}"
      else
        rm -f "$tmp"
        echo "FAILED: could not update ${EDIT_FILES[i]}"; failed=1
      fi
    else
      [ -n "$tmp" ] && rm -f "$tmp"
      echo "FAILED: could not prepare temp file for ${EDIT_FILES[i]}, so it was not edited"; failed=1
    fi
  done
  for ((i=0; i<${#PATHS[@]}; i++)); do
    forget_prefs "${PATHS[i]}"
    forget_app "${PATHS[i]}"
    case "${PATHS[i]}" in "$LIB"/Services/*) touched_services=1 ;; esac
    rm -rf -- "${PATHS[i]}"
    if [ -e "${PATHS[i]}" ] || [ -L "${PATHS[i]}" ]; then echo "STILL THERE: ${PATHS[i]}"; failed=1; fi
  done
  if [ "$touched_services" = 1 ] && [ -x /System/Library/CoreServices/pbs ]; then
    /System/Library/CoreServices/pbs -update >/dev/null 2>&1 || true
  fi
  for ((i=0; i<${#EMPTY_DIRS[@]}; i++)); do
    if [ -d "${EMPTY_DIRS[i]}" ] && [ -z "$(find "${EMPTY_DIRS[i]}" -mindepth 1 -maxdepth 1 ! -name .DS_Store 2>/dev/null | head -n 1)" ]; then
      rm -f -- "${EMPTY_DIRS[i]}/.DS_Store"
      rmdir -- "${EMPTY_DIRS[i]}" 2>/dev/null || { echo "STILL THERE: ${EMPTY_DIRS[i]}"; failed=1; }
    fi
  done

  echo
  if [ "$failed" = 0 ]; then echo "Done. Everything listed for $title is gone."
  else
    echo "Finished, but some items could not be removed (see above)."
    echo 'For "Operation not permitted", give your terminal Full Disk Access in System Settings > Privacy & Security, then run this again.'
    return 1
  fi
}
