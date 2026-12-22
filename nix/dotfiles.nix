# Dotfiles, linked by home-manager in place of stow.
#
# Every link points into this checkout, so edits land at once, as with stow.
# Rebuild only to add or remove a link.
# Private files link into packages/private, the local clone of the private repo:
# edits there apply at once too, and a fresh machine needs that clone before switching.
{
  config,
  lib,
  pkgs,
  private,
  ...
}:
let
  repo = "${config.home.homeDirectory}/workspaces/personal/.dotfiles";
  live = path: config.lib.file.mkOutOfStoreSymlink "${repo}/packages/${path}";
  livePrivate = path: live "private/${path}";
  # The names come from the flake input, because pure evaluation cannot read the
  # local clone, and listing them here would publish them.
  # A new private git file therefore needs a push and `nix flake update private`.
  privateGitNames = builtins.attrNames (builtins.readDir "${private}/git/.config/git");
in
{
  home.file = {
    "AGENTS.md".source = live "agents/config/AGENTS.md";
    ".claude/CLAUDE.md".source = live "agents/config/AGENTS.md";
    ".claude/mcp".source = live "claude/config/mcp";
    # Claude Code rewrites settings.json from /config and permission prompts.
    ".claude/settings.json".source = live "claude/config/settings.json";

    ".gitconfig".source = live "git/config/.gitconfig";
    ".gitignore".source = live "git/config/dot-gitignore";
    ".tmux.conf".source = live "tmux/config/.tmux.conf";
    ".tmux.conf.local".source = live "tmux/config/.tmux.conf.local";
    ".local/scripts".source = live "bin/config/.local/scripts";
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    ".skhdrc".source = live "skhd/config/.skhdrc";
    ".finicky.js".source = livePrivate "finicky/.finicky.js";
  };

  # Not in ~/.config/zsh: that whole directory links into the private repo.
  xdg.dataFile."zsh/functions.zsh".source = live "zsh/config/functions.zsh";

  xdg.configFile = {
    "nvim".source = live "nvim/config/.config/nvim";
    "ghostty".source = live "ghostty/config/.config/ghostty";

    # opencode keeps node_modules and state next to its config, so link files, not the directory.
    "opencode/opencode.json".source = live "opencode/config/opencode.json";
    "opencode/tui.json".source = live "opencode/config/tui.json";
    "opencode/opencode-notifier.json".source = live "opencode/config/opencode-notifier.json";
    "opencode/agents".source = live "opencode/config/agents";
    "opencode/AGENTS.md".source = live "agents/config/AGENTS.md";

    # Watson writes frames and state next to its config, so link only the config file.
    "watson/config".source = live "watson/config/.config/watson/config";

    # Profiles for ocenv; they name customer workspaces, so they live in the private repo.
    "ocenv/profiles.toml".source = livePrivate "ocenv/.config/ocenv/profiles.toml";

    # The whole directory, not the file: stow left ~/.config/zsh as a link into the
    # submodule, and home-manager must replace that link rather than write through it.
    "zsh".source = livePrivate "zsh/.config/zsh";
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    "aerospace".source = live "aerospace/config/.config/aerospace";
    "sketchybar".source = live "sketchybar/config/.config/sketchybar";
    # Karabiner rewrites karabiner.json and keeps backups beside it.
    "karabiner".source = live "karabiner/config/.config/karabiner";
  }
  # Work identities and URL rewrites, included by .gitconfig.
  // lib.genAttrs' privateGitNames (
    name: lib.nameValuePair "git/${name}" { source = livePrivate "git/.config/git/${name}"; }
  );
}
