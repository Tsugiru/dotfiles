#!/usr/bin/env bash
set -euo pipefail

# Exit if fish isn’t installed yet
if ! command -v fish >/dev/null 2>&1; then
  echo "[fish] fish not installed; skipping plugins" >&2
  exit 0
fi

# 1) Install fisher if missing (use fish's 'begin; ...; end' grouping)
fish -c 'functions -q fisher; or begin; curl -sL https://git.io/fisher | source; and fisher install jorgebucaran/fisher; end'

# 2) Ensure fzf binary exists on Arch (keeps Bash installer minimal)
if ! command -v fzf >/dev/null 2>&1; then
  sudo pacman --noconfirm --needed -S fzf
fi

# 3) Install plugins idempotently
fish -c 'fisher list | string match -q "PatrickF1/fzf.fish"; or fisher install PatrickF1/fzf.fish'
fish -c 'fisher list | string match -q "jethrokuan/z"; or fisher install jethrokuan/z'

# 4) Useful universal vars (idempotent)
fish -c 'set -Ux EDITOR nvim; set -Ux VISUAL nvim'
fish -c 'set -Ux FZF_DEFAULT_COMMAND "rg --files --hidden --follow --glob '\''!.git'\''"; set -Ux fzf_fd_opts --hidden --exclude=.git --color=never'
