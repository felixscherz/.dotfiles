# .zprofile resets PATH, dropping what /etc/zshenv set up for Nix.
# Sourced after homebrew.sh, so Nix-managed tools win over Homebrew's.
addToPathFront /nix/var/nix/profiles/default/bin
addToPathFront /run/current-system/sw/bin
addToPathFront "/etc/profiles/per-user/$USER/bin"
