#!/bin/bash
# Runs every other remove-*.sh in this folder: shows everything first, asks once, then removes.
# A tool that is still open is skipped, and the rest carry on.
# Usage: ./remove-all.sh [--dry-run] [--quit] [--yes]
. "$(dirname "$0")/_common.sh"

quit=(); [ "$QUIT" = 0 ] || quit=(--quit)
HERE="$(cd "$(dirname "$0")" && pwd)"
PLANS="$(mktemp -d "$TMP/begone.XXXXXX")" || die "could not create a temp folder"
trap 'rm -rf -- "$PLANS"' EXIT

echo "Looking for AI tools..." >&2
names=(); pids=()
for script in "$HERE"/remove-*.sh; do
  name="$(basename "$script" .sh)"; name="${name#remove-}"
  [ "$name" != all ] || continue
  /bin/bash "$script" --dry-run ${quit[@]+"${quit[@]}"} > "$PLANS/$name" 2>"$PLANS/$name.err" &
  names+=("$name"); pids+=("$!")
done

found=(); clean=""
for ((i=0; i<${#names[@]}; i++)); do
  name="${names[i]}"
  if ! wait "${pids[i]}"; then cat "$PLANS/$name" "$PLANS/$name.err"; die "checking $name failed, so nothing was changed"; fi
  if grep -q "^$NOTHING_LEFT" "$PLANS/$name"; then clean="$clean $name"; continue; fi
  found+=("$name"); grep -v '^Dry run:' "$PLANS/$name"; echo
done

[ -z "$clean" ] || echo "Nothing found for:$clean"
if [ "${#found[@]}" -eq 0 ]; then echo "This Mac is clean."; exit 0; fi
if [ "$DRY_RUN" = 1 ]; then echo "Dry run: nothing was changed."; exit 0; fi
confirm

removed=""; running=""; failed=""
for name in "${found[@]}"; do
  echo; echo "── $name ──"
  /bin/bash "$HERE/remove-$name.sh" --yes ${quit[@]+"${quit[@]}"}; rc=$?
  case "$rc" in
    0) removed="$removed $name" ;;
    "$EXIT_RUNNING") running="$running $name" ;;
    *) failed="$failed $name" ;;
  esac
done

echo
[ -z "$removed" ] || echo "Removed:$removed"
[ -z "$running" ] || echo "Skipped, still running (see above):$running"
[ -z "$failed" ] || echo "Not fully removed (see above):$failed"
[ -z "$running$failed" ]
