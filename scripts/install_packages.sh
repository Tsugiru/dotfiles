#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

detect_pkg_manager() {
  if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    source /etc/os-release
    case "${ID:-} ${ID_LIKE:-}" in
      *arch*)   echo "pacman"; return ;;
      *debian*|*ubuntu*) echo "apt"; return ;;
      *fedora*|*rhel*)   echo "dnf"; return ;;
    esac
  fi

  if command -v apt-get >/dev/null 2>&1; then
    echo "apt"
  elif command -v pacman >/dev/null 2>&1; then
    echo "pacman"
  elif command -v dnf >/dev/null 2>&1; then
    echo "dnf"
  else
    echo "unknown"
  fi
}

read_pkg_list() {
  local file="$1"
  grep -vE '^\s*(#|$)' "$file" || true
}

install_nerd_font() {
  if command -v fc-list >/dev/null 2>&1 && [[ -n "$(fc-list : family 2>/dev/null | grep -i 'FiraCode Nerd Font' || true)" ]]; then
    echo "[fonts] FiraCode Nerd Font already installed"
    return 0
  fi

  echo "[fonts] Installing FiraCode Nerd Font to ~/.local/share/fonts..."
  local font_dir="$HOME/.local/share/fonts/FiraCodeNerdFont"
  local tmp_dir
  tmp_dir="$(mktemp -d)"
  mkdir -p "$font_dir"

  if curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.tar.xz" -o "$tmp_dir/FiraCode.tar.xz"; then
    tar -xf "$tmp_dir/FiraCode.tar.xz" -C "$font_dir"
    command -v fc-cache >/dev/null 2>&1 && fc-cache -f "$font_dir"
    echo "[fonts] FiraCode Nerd Font installed"
  else
    echo "[fonts] Warning: failed to download FiraCode Nerd Font" >&2
  fi
  rm -rf "$tmp_dir"
}

setup_debian_shims() {
  mkdir -p "$HOME/.local/bin"
  if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
    ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
    echo "[shim] ~/.local/bin/fd -> $(command -v fdfind)"
  fi
  if command -v batcat >/dev/null 2>&1 && ! command -v bat >/dev/null 2>&1; then
    ln -sf "$(command -v batcat)" "$HOME/.local/bin/bat"
    echo "[shim] ~/.local/bin/bat -> $(command -v batcat)"
  fi
}

PKG_MGR="$(detect_pkg_manager)"
LIST_FILE="${1:-}"

if [[ -z "$LIST_FILE" ]]; then
  case "$PKG_MGR" in
    pacman) LIST_FILE="$REPO_DIR/packages/arch.txt" ;;
    apt)    LIST_FILE="$REPO_DIR/packages/debian.txt" ;;
    dnf)    LIST_FILE="$REPO_DIR/packages/fedora.txt" ;;
    *)
      echo "Unsupported package manager. Pass a package list explicitly: $0 <packages/file.txt>" >&2
      exit 1
      ;;
  esac
fi

[[ -f "$LIST_FILE" ]] || { echo "Missing package list: $LIST_FILE" >&2; exit 1; }
mapfile -t PKGS < <(read_pkg_list "$LIST_FILE")

if [[ ${#PKGS[@]} -eq 0 ]]; then
  echo "No packages listed in $LIST_FILE"
  exit 0
fi

echo "[packages] Detected manager '$PKG_MGR', using $(basename "$LIST_FILE")"

case "$PKG_MGR" in
  pacman)
    sudo pacman --noconfirm --needed -S "${PKGS[@]}"
    ;;
  apt)
    sudo apt-get update
    INSTALLABLE=()
    for pkg in "${PKGS[@]}"; do
      if apt-cache show "$pkg" >/dev/null 2>&1; then
        INSTALLABLE+=("$pkg")
      else
        echo "[packages] Skipping unavailable apt package: $pkg" >&2
      fi
    done
    if [[ ${#INSTALLABLE[@]} -gt 0 ]]; then
      sudo apt-get install -y "${INSTALLABLE[@]}"
    fi
    setup_debian_shims
    install_nerd_font
    ;;
  dnf)
    sudo dnf install -y --skip-unavailable "${PKGS[@]}"
    install_nerd_font
    ;;
  *)
    echo "Cannot auto-install packages with unknown package manager." >&2
    exit 1
    ;;
esac
