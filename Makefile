SHELL := /usr/bin/env bash
.DEFAULT_GOAL := help

STOW_DIR  := $(shell pwd)/stow
SCRIPTS   := $(shell pwd)/scripts
STOW_PKGS := bash bin kitty nvim tmux

.PHONY: help bootstrap link unlink relink blesh doctor

help: ## Show tasks
	@awk 'BEGIN {FS = ":.*##"}; /^[a-zA-Z_-]+:.*##/ {printf "\033[36m%-16s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

bootstrap: ## Install pkgs -> stow -> ble.sh + bashrc hook -> doctor
	@"$(SCRIPTS)/install_packages.sh"
	@"$(SCRIPTS)/link.sh" "$(STOW_DIR)"
	@"$(SCRIPTS)/install_blesh.sh"
	@"$(SCRIPTS)/doctor.sh"

link: ## Symlink stow packages (with automatic conflict backups)
	@"$(SCRIPTS)/link.sh" "$(STOW_DIR)"

unlink: ## Remove symlinks
	@stow -D -v -t $$HOME -d "$(STOW_DIR)" $(STOW_PKGS)

relink: ## Clean re-link
	@$(MAKE) unlink || true
	@$(MAKE) link

blesh: ## (Re)install ble.sh from source & ensure ~/.bashrc hook
	@"$(SCRIPTS)/install_blesh.sh" --force

doctor: ## Run environment sanity checks
	@"$(SCRIPTS)/doctor.sh"
