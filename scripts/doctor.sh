#!/usr/bin/env bash
set -euo pipefail

ok()   { printf "\033[32m✔\033[0m %s\n" "$1"; }
warn() { printf "\033[33m⚠\033[0m %s\n" "$1"; }
err()  { printf "\033[31m✘\033[0m %s\n" "$1"; }

# tools
command -v stow  >/dev/null && ok "stow installed"  || err "stow missing"
command -v fish  >/dev/null && ok "fish installed"  || warn "fish missing"
command -v nvim  >/dev/null && ok "nvim installed"  || warn "nvim missing"
command -v kitty >/dev/null && ok "kitty installed" || warn "kitty missing"
command -v tmux  >/dev/null && ok "tmux installed"  || warn "tmux missing"

# links/config
[[ -L "$HOME/.config/kitty/kitty.conf" ]] && ok "kitty.conf linked" || warn "~/.config/kitty/kitty.conf not a symlink"
[[ -d "$HOME/.config/nvim"              ]] && ok "nvim config present" || warn "~/.config/nvim missing"
[[ -L "$HOME/.tmux.conf"                ]] && ok ".tmux.conf linked" || warn "~/.tmux.conf not a symlink"

# fish plugins & env (skip if fish absent)
if command -v fish >/dev/null; then
  fish -c 'fisher --version' >/dev/null 2>&1 && ok "fisher present" || warn "fisher not installed"
  fish -c 'fisher list | string match -q "patrickf1/fzf.fish"' && ok "fzf.fish installed" || warn "fzf.fish missing"
  fish -c 'fisher list | string match -q "jethrokuan/z"' && ok "z plugin installed" || warn "z plugin missing"
  fish -c 'set -q EDITOR; and test "$EDITOR" = "nvim"' && ok "EDITOR=nvim" || warn "EDITOR not set to nvim"
  fish -c 'set -q FZF_DEFAULT_COMMAND' && ok "FZF_DEFAULT_COMMAND set" || warn "FZF_DEFAULT_COMMAND not set"
fi

exit 0
