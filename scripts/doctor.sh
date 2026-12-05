#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

ok()   { printf "\033[32m✔\033[0m %s\n" "$1"; }
warn() { printf "\033[33m⚠\033[0m %s\n" "$1"; }
err()  { printf "\033[31m✘\033[0m %s\n" "$1"; }

is_stowed() {
  [[ -e "$1" && "$(readlink -f "$1" 2>/dev/null || true)" == "$REPO_DIR/"* ]]
}

# Core tools
command -v stow >/dev/null && ok "stow installed" || err "stow missing"
command -v bash >/dev/null && ok "bash installed" || err "bash missing"
command -v gawk >/dev/null && ok "gawk installed" || warn "gawk missing (needed to build ble.sh)"
command -v fzf  >/dev/null && ok "fzf installed"  || warn "fzf missing"
command -v rg   >/dev/null && ok "ripgrep installed" || warn "ripgrep missing"
(command -v fd >/dev/null || command -v fdfind >/dev/null) && ok "fd installed" || warn "fd missing"
(command -v bat >/dev/null || command -v batcat >/dev/null) && ok "bat installed" || warn "bat missing"
(command -v fortune >/dev/null || [[ -x /usr/games/fortune ]]) && ok "fortune installed" || warn "fortune missing"
command -v nvim  >/dev/null && ok "nvim installed"  || warn "nvim missing"
command -v kitty >/dev/null && ok "kitty installed" || warn "kitty missing"
command -v tmux  >/dev/null && ok "tmux installed"  || warn "tmux missing"

# Symlinks & configs
is_stowed "$HOME/.config/bash/bashrc"      && ok ".config/bash/bashrc linked" || warn "~/.config/bash/bashrc not linked"
is_stowed "$HOME/.blerc"                   && ok ".blerc linked"              || warn "~/.blerc not linked"
[[ -f "$HOME/.bashrc" ]] && grep -Fq '.config/bash/bashrc' "$HOME/.bashrc" \
  && ok "~/.bashrc sources ~/.config/bash/bashrc" || warn "~/.bashrc does not source ~/.config/bash/bashrc"
[[ -f "$HOME/.local/share/blesh/ble.sh" ]] && ok "ble.sh installed"           || warn "ble.sh missing (~/.local/share/blesh/ble.sh)"
is_stowed "$HOME/.config/kitty/kitty.conf" && ok "kitty.conf linked"          || warn "~/.config/kitty/kitty.conf not linked"
is_stowed "$HOME/.config/nvim/init.lua"    && ok "nvim config linked"         || warn "~/.config/nvim/init.lua not linked"
is_stowed "$HOME/.tmux.conf"               && ok ".tmux.conf linked"          || warn "~/.tmux.conf not linked"
is_stowed "$HOME/.local/bin/yank"          && ok "yank linked"                || warn "~/.local/bin/yank not linked"

# Interactive Bash environment checks
if [[ -f "$HOME/.bashrc" ]]; then
  bash --rcfile "$HOME/.bashrc" -ic '[[ "${EDITOR:-}" == "nvim" ]]' </dev/null >/dev/null 2>&1 \
    && ok "EDITOR=nvim" || warn "EDITOR not set to nvim"
  bash --rcfile "$HOME/.bashrc" -ic '[[ -n "${FZF_DEFAULT_COMMAND:-}" ]]' </dev/null >/dev/null 2>&1 \
    && ok "FZF_DEFAULT_COMMAND set" || warn "FZF_DEFAULT_COMMAND not set"
fi

exit 0
