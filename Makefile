SHELL := /usr/bin/env bash
.DEFAULT_GOAL := help

STOW_DIR := $(shell pwd)/stow
SCRIPTS  := $(shell pwd)/scripts

help: ## Show tasks
	@awk 'BEGIN {FS = ":.*##"}; /^[a-zA-Z_-]+:.*##/ {printf "\033[36m%-16s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

bootstrap: ## Install pkgs → stow → fish plugins → doctor
	@"$(SCRIPTS)/install_packages.sh" packages/arch.txt
	@"$(SCRIPTS)/link.sh" $(STOW_DIR)
	@"$(SCRIPTS)/fish_plugins.sh"
	@"$(SCRIPTS)/doctor.sh"

link: ## Symlink stow packages
	@stow -v -t $$HOME -d $(STOW_DIR) bin fish kitty nvim tmux

unlink: ## Remove symlinks
	@stow -D -v -t $$HOME -d $(STOW_DIR) bin fish kitty nvim tmux

relink: ## Clean re-link
	@$(MAKE) unlink || true
	@$(MAKE) link

plugins: ## (Re)install fish plugins headlessly
	@"$(SCRIPTS)/fish_plugins.sh"
