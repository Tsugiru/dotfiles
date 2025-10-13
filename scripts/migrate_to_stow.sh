#!/usr/bin/env bash
set -euo pipefail

# Ensure we're at repo root
repo_dir=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$repo_dir"

mkdir -p stow/kitty/.config/kitty stow/nvim/.config stow/fish/.config/fish/functions stow/tmux stow/bin/.local/bin

# 1) kitty -> stow
if [[ -f kitty/kitty_linux.conf ]]; then
  git mv -k kitty/themes stow/kitty/.config/kitty/ || true
  # rename linux variant to canonical name inside stow tree
  cp -n kitty/kitty_linux.conf stow/kitty/.config/kitty/kitty.conf
  git rm -f kitty/kitty_linux.conf || true
else
  echo "[warn] kitty/kitty_linux.conf not found; adjust manually."
fi

# 2) nvim -> stow
if [[ -d nvim ]]; then
  git mv -k nvim stow/nvim/.config/ || true
fi

# 3) fish -> stow
if [[ -d fish/colors ]]; then
  git mv -k fish/colors stow/fish/.config/fish/ || true
fi
if [[ -d fish/user_functions ]]; then
  git mv -k fish/user_functions stow/fish/.config/fish/functions/ || true
fi

# 4) tmux -> stow
if [[ -f .tmux.conf ]]; then
  git mv -k .tmux.conf stow/tmux/.tmux.conf || true
fi

# 5) yank -> stow
if [[ -f yank ]]; then
  git mv -k yank stow/bin/.local/bin/yank || true
fi

echo "
[ok] Staged moves to stow/; review with 'git status' then decide what to commit."
