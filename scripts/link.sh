#!/usr/bin/env bash
set -euo pipefail
STOW_DIR=${1:-stow}
[[ -d "$STOW_DIR" ]] || { echo "Usage: $0 <stow_dir>"; exit 1; }
backup_script="$(dirname "$0")/backup.sh"

# pre-scan for conflicts via stow’s stderr, back them up, then stow again
while IFS= read -r pkg; do
  [[ -z "$pkg" ]] && continue
  echo "[link] Stowing $pkg"
  stow -v -t "$HOME" -d "$STOW_DIR" "$pkg" 2> >(grep -Eo 'existing target is not a link: .*' || true) | \
  while read -r line; do
    path=${line#*: }
    "$backup_script" "$path"
  done
  stow -v -t "$HOME" -d "$STOW_DIR" "$pkg"
done < <(find "$STOW_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
