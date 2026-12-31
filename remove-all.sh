#!/bin/bash
# Runs every other remove-*.sh in this folder: shows everything first, asks once, then removes.
# A tool that is still open is skipped, and the rest carry on.
# Usage: ./remove-all.sh [--dry-run] [--yes]
. "$(dirname "$0")/_common.sh"

found=(); clean=""; done_=""; running=""; failed=""
for script in "$(dirname "$0")"/remove-*.sh; do
  name="$(basename "$script" .sh)"; name="${name#remove-}"
  [ "$name" != all ] || continue
  if ! out="$(/bin/bash "$script" --dry-run)"; then echo "$out"; die "the $name check failed, so nothing was changed"; fi
  case "$out" in
    *"$NOTHING_LEFT"*) clean="$clean $name" ;;
    *) found+=("$script"); printf '%s\n\n' "${out%Dry run:*}" ;;
  esac
done

[ -z "$clean" ] || echo "Nothing found for:$clean"
if [ "${#found[@]}" -eq 0 ]; then echo "This Mac is clean."; exit 0; fi
if [ "$DRY_RUN" = 1 ]; then echo "Dry run: nothing was changed."; exit 0; fi
confirm

for script in "${found[@]}"; do
  name="$(basename "$script" .sh)"; name="${name#remove-}"
  echo; echo "── $name ──"
  /bin/bash "$script" --yes; rc=$?
  case "$rc" in
    0) done_="$done_ $name" ;;
    "$EXIT_RUNNING") running="$running $name" ;;
    *) failed="$failed $name" ;;
  esac
done

echo
[ -z "$done_" ] || echo "Removed:$done_"
[ -z "$running" ] || echo "Skipped, still running (quit them, then run this again):$running"
[ -z "$failed" ] || echo "Not fully removed (see above):$failed"
[ -z "$running$failed" ]
