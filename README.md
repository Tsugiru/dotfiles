# dotfiles (Arch + fish + GNU Stow)

Minimal, reproducible setup for my Arch machines using **fish** and **GNU Stow**.  
Idempotent: safe to re-run; existing real files are backed up as `*.bak.YYYYMMDD-HHMMSS`.

---

## Quick start (fresh Arch)

```bash
# 1) clone
git clone git@github.com:tsugiru/dotfiles.git ~/.dotfiles
cd ~/.dotfiles

# 2) install core packages (Arch)
./scripts/install_packages.sh packages/arch.txt

# 3) link dotfiles with backups
./scripts/link.sh stow

# 4) fish plugins (fisher, fzf.fish, z) + env
./scripts/fish_plugins.sh

# 5) sanity checks
./scripts/doctor.sh
```

Tip: chsh may need a real TTY; if it fails in step 2, run chsh -s $(command -v fish) later.

## Everyday Commands
```bash
make bootstrap   # install → stow → fish plugins → doctor (one-shot setup)
make link        # re-link after edits
make unlink      # remove symlinks
make relink      # clean re-link
make plugins     # reinstall fish plugins headlessly
```

## Layout
```bash
stow/
  fish/
    .config/fish/
      config.fish                # (minimal; most logic lives in conf.d)
      conf.d/
        10-paths.fish            # ensures ~/.local/bin on PATH
        20-env.fish              # EDITOR/FZF defaults
        25-fzf-bindings.fish     # (optional) fzf keybindings
      colors/**                  # fish color themes
      functions/user_functions/**# custom functions
  kitty/
    .config/kitty/
      kitty.conf
      themes/**
  nvim/
    .config/nvim/**              # my Neovim config
  tmux/
    .tmux.conf
  bin/
    .local/bin/yank              # OSC52 helper (executable)
```

## Notes
Backups: The linker auto-moves blocking files to `*.bak.TIMESTAMP` before symlinking.
fish plugins: Installed via fisher: `PatrickF1/fzf.fish` and `jethrokuan/z`.
fzf binary: If missing, the plugin script installs `fzf` via `pacman`.
i3 + kitty: To use kitty on `$mod+Enter`, set in `~/.config/i3/config`:

```bash
bindsym $mod+Return exec kitty
```

SSH for GitHub: Ensure openssh is installed (`openssh` is in `packages/arch.txt`).

## Troubleshooting
Stow errors (“existing target is not a link”)
Use the provided linker (`./scripts/link.sh`) — it auto-backs up conflicts, then re-runs stow.
