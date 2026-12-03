# AGENTS.md

## Build/Install/Lint Commands
- **Apply (macOS)**: `sudo darwin-rebuild switch --flake .#macbook`; check first with `darwin-rebuild build --flake .#macbook`
- **Apply (Linux)**: `nix run home-manager -- switch --flake .#linux`
- **Update pinned versions**: `nix flake update`, then apply; `nix flake update private` after pushing the private repo
- **Lint/Format**: `pre-commit run --all-files` (runs stylua, yamlfmt, yaml/whitespace checks)
- **Format Lua only**: `stylua packages/nvim/config/.config/nvim/`
- **Format Nix**: `nixfmt flake.nix nix/*.nix`

## Code Style

### Lua (packages/nvim/config/.config/nvim/)
- Formatted by StyLua (tabs, ~120 char lines)
- Plugin files return a single lazy.nvim spec table
- Autocommand groups prefixed with `custom_`
- Keymaps use `<leader>` prefix

### Shell Scripts
- Shebang: `#!/usr/bin/env bash` or `#!/usr/bin/env zsh`
- Use `set -e` for error handling, quote variables: `"$VAR"`

## Commits
- Follow Conventional Commits format (enforced by commitizen)

## Structure
- `flake.nix` — inputs pinned in `flake.lock`; `darwinConfigurations.macbook` and `homeConfigurations.linux`
- `nix/darwin.nix` — macOS system: Nix settings, PATH, fonts, `system.defaults`, Homebrew taps, brews and casks. Cleanup is `zap`: anything installed with Homebrew but not listed here is removed on the next switch
- `nix/home.nix` — user packages from nixpkgs, shared by macOS and Linux
- `nix/zsh.nix` — session variables, PATH, and zsh with oh-my-zsh and plugins
- `nix/dotfiles.nix` — links `packages/<name>/config/` files into `$HOME`. Every link points into this checkout, so edits apply at once; a switch is only needed to add or remove a link. A new file needs an entry here
- `packages/<name>/config/` — the config files themselves, laid out as under `$HOME`
- `packages/private/` — ignored local clone of the private repo, which the dotfile links point into, so edits apply at once. Clone it before the first switch on a new machine. The private git file names still come from the `private` flake input, so a new file there needs a push and `nix flake update private`
- Flakes only see git-tracked files: `git add` new files before building
