#!/usr/bin/env bash
set -euo pipefail
target=${1:?usage: backup.sh <path>}
if [[ -e "$target" && ! -L "$target" ]]; then
  ts=$(date +%Y%m%d-%H%M%S)
  mv "$target" "$target.bak.$ts"
  echo "[backup] $target -> $target.bak.$ts"
fi
