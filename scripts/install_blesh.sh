#!/usr/bin/env bash
set -euo pipefail

BLESH_FILE="$HOME/.local/share/blesh/ble.sh"
BASHRC="$HOME/.bashrc"
HOOK_LINE='[[ -f ~/.config/bash/bashrc ]] && source ~/.config/bash/bashrc'

# Idempotently ensure ~/.bashrc sources ~/.config/bash/bashrc without overriding native ~/.bashrc
touch "$BASHRC"
if ! grep -Fq '.config/bash/bashrc' "$BASHRC"; then
  printf '\n# Load portable dotfiles Bash config (ble.sh, env, fortune)\n%s\n' "$HOOK_LINE" >> "$BASHRC"
  echo "[bash] Appended ~/.config/bash/bashrc hook to $BASHRC"
else
  echo "[bash] $BASHRC already sources ~/.config/bash/bashrc"
fi

if [[ -f "$BLESH_FILE" && "${1:-}" != "--force" ]]; then
  echo "[ble.sh] Already installed at $BLESH_FILE (pass --force to reinstall)"
  exit 0
fi

for cmd in git make gawk; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "[ble.sh] Missing required build tool '$cmd'. Run install_packages.sh first." >&2
    exit 1
  fi
done

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "[ble.sh] Cloning and building akinomyoga/ble.sh..."
git clone --recursive --depth 1 --shallow-submodules https://github.com/akinomyoga/ble.sh.git "$TMP_DIR/ble.sh"
make -C "$TMP_DIR/ble.sh" install PREFIX="$HOME/.local"
echo "[ble.sh] Installed to $BLESH_FILE"
