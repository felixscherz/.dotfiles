# AGENTS.md

## Build/Install/Lint Commands
- **Install all**: `./install.sh`
- **Install specific**: `./install.sh nvim zsh tmux`
- **Link only**: `./link.sh` (all) or `./link.sh nvim zsh` - symlinks without installing software
- **Remove symlinks**: `./unlink.sh` (all) or `./unlink.sh nvim zsh` - to move the repo: `unlink.sh`, move, `link.sh`
- **macOS system (nix-darwin)**: `sudo darwin-rebuild switch --flake .#macbook` - CLI tools (`nix/home.nix`), Homebrew casks and fonts (`nix/darwin.nix`); check first with `darwin-rebuild build --flake .#macbook`
- **Update pinned versions**: `nix flake update`, then rebuild
- **Lint/Format**: `pre-commit run --all-files` (runs stylua, yamlfmt, yaml/whitespace checks)
- **Format Lua only**: `stylua packages/nvim/config/.config/nvim/`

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
- `packages/<name>/config/` — stow source (symlinked to $HOME)
- GNU Stow links entries from each package's `config/` directory into the target. Changes below an already-symlinked directory are available immediately; adding a new top-level entry may require rerunning `./install.sh <name>` to create its symlink.
- `packages/<name>/install.sh` - installs dependencies, then runs `link.sh`
- `packages/<name>/link.sh` - the package's only stow calls; honours `$STOW_ACTION` so `unlink.sh` can reuse it
- `lib.sh` — shared helpers (install_package, stow_it, is_macos, etc.)
- `packages.txt` — ordered list of packages for full install
- `flake.nix`, `nix/` — nix-darwin and home-manager; on macOS they own installed software, stow still links the dotfiles. Flakes only see git-tracked files: `git add` new files before building
