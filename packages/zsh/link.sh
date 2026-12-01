#!/usr/bin/env bash
set -e
source "$(dirname "$0")/../../lib.sh"
stow_it zsh
# Stow work-specific zsh config, sourced by .zshrc when present
stow "$STOW_ACTION" --dir="$DOTFILES_DIR/packages/private" --target="$HOME" zsh
