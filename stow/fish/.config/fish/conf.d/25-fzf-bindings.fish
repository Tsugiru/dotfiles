# only in interactive shells
status is-interactive; or exit 0

# enable default fzf keybindings if available
functions -q fzf_configure_bindings; and fzf_configure_bindings
