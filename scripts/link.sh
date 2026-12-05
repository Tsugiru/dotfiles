#!/usr/bin/env bash
set -euo pipefail

STOW_DIR=${1:-stow}
[[ -d "$STOW_DIR" ]] || { echo "Usage: $0 <stow_dir>"; exit 1; }
backup_script="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/backup.sh"

while IFS= read -r pkg; do
  [[ -z "$pkg" ]] && continue
  echo "[link] Stowing $pkg"

  # 1) Back up any foreign/broken directory symlinks in $HOME along this package's tree
  while IFS= read -r dir_rel; do
    [[ -z "$dir_rel" ]] && continue
    src_dir="$STOW_DIR/$pkg/$dir_rel"
    target_dir="$HOME/$dir_rel"
    if [[ -L "$target_dir" && "$(readlink -f "$target_dir" 2>/dev/null || true)" != "$(readlink -f "$src_dir")" ]]; then
      "$backup_script" "$target_dir"
    fi
  done < <(find "$STOW_DIR/$pkg" -mindepth 1 -type d -printf '%P\n')

  # 2) Back up any pre-existing file/symlink target in $HOME that doesn't resolve into this stow package
  while IFS= read -r rel; do
    [[ -z "$rel" ]] && continue
    src="$STOW_DIR/$pkg/$rel"
    target="$HOME/$rel"
    if [[ -e "$target" || -L "$target" ]]; then
      if [[ "$(readlink -f "$target" 2>/dev/null || true)" != "$(readlink -f "$src")" ]]; then
        "$backup_script" "$target"
      fi
    fi
  done < <(find "$STOW_DIR/$pkg" \( -type f -o -type l \) -printf '%P\n')

  stow -R -v -t "$HOME" -d "$STOW_DIR" "$pkg"
done < <(find "$STOW_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
