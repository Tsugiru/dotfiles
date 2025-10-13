#!/usr/bin/env bash
set -euo pipefail

LIST_FILE=${1:-packages/arch.txt}
[[ -f "$LIST_FILE" ]] || { echo "missing $LIST_FILE"; exit 1; }

sudo pacman --noconfirm --needed -S $(grep -vE '^\s*#' "$LIST_FILE" | grep -vE '^\s*$' || true)

# make fish a valid login shell (optional)
if command -v fish >/dev/null 2>&1; then
  grep -qE '^.*/fish$' /etc/shells || echo "$(command -v fish)" | sudo tee -a /etc/shells >/dev/null
  chsh -s "$(command -v fish)" "$USER" || true
fi
