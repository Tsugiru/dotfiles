# dotfiles (Bash + ble.sh + GNU Stow)

Minimal, portable Linux dotfiles using **Bash**, **ble.sh**, and **GNU Stow** across **Debian / Ubuntu**, **Arch**, and **Fedora**.
Idempotent: safe to re-run; existing conflicting files in `$HOME` are backed up as `*.bak.YYYYMMDD-HHMMSS`, and your machine's native `~/.bashrc` is preserved.

---

## Quick start

```bash
# 1) Clone
git clone git@github.com:tsugiru/dotfiles.git ~/dotfiles
cd ~/dotfiles

# 2) One-shot setup (packages -> stow -> ble.sh + bashrc hook -> doctor)
./bootstrap.sh
```

Or run individual steps:

```bash
./scripts/install_packages.sh   # Auto-detects apt / pacman / dnf (or pass packages/<distro>.txt)
./scripts/link.sh stow          # Symlinks stow/* into $HOME with backups
./scripts/install_blesh.sh      # Appends source hook to ~/.bashrc & builds ble.sh into ~/.local/share/blesh
./scripts/doctor.sh             # Sanity checks
```

## Everyday Commands

```bash
make bootstrap   # install -> stow -> ble.sh -> doctor (one-shot setup)
make link        # re-link stow packages (backs up conflicts)
make unlink      # remove symlinks
make relink      # clean re-link
make blesh       # (re)install ble.sh from source & ensure ~/.bashrc hook
make doctor      # run health checks
```

## Layout

```text
packages/
  arch.txt                       # Pacman package list
  debian.txt                     # Apt package list (Debian / Ubuntu)
  fedora.txt                     # DNF package list
stow/
  bash/
    .config/bash/bashrc          # Portable interactive Bash config (PATH, env, fortune, ble.sh)
    .blerc                       # ble.sh config (fzf completion & keybindings)
  bin/
    .local/bin/yank              # OSC52 / X11 / tmux clipboard helper
  kitty/
    .config/kitty/
      kitty.conf
      themes/**
  nvim/
    .config/nvim/**              # Neovim config (lazy.nvim + Mason + Treesitter)
  tmux/
    .tmux.conf                   # Tmux config + auto-TPM bootstrap
```

## Notes

- **Non-destructive `~/.bashrc`**: `~/.bashrc` itself is **not** symlinked by Stow, so system defaults and local aliases remain intact. `install_blesh.sh` appends a single `source ~/.config/bash/bashrc` line to `~/.bashrc` if not already present.
- **Debian / Ubuntu shims & fonts**: `install_packages.sh` creates `~/.local/bin/fd -> fdfind` and `~/.local/bin/bat -> batcat` shims and installs `FiraCode Nerd Font` into `~/.local/share/fonts/`.
