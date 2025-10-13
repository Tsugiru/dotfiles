# Only in interactive shells
status is-interactive; or exit 0

# Ensure ~/.local/bin is on PATH early
if test -d ~/.local/bin
    fish_add_path ~/.local/bin
end
