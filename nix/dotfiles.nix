# Dotfiles, linked by home-manager in place of stow.
#
# `live` links point into this checkout, so edits land in the repo at once,
# as with stow. Use them for configs edited often or rewritten by their app.
# The rest are copies in the Nix store and change on the next rebuild.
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
  privateGitDir = "${private}/git/.config/git";
in
{
  home.file = {
    "AGENTS.md".source = live "agents/config/AGENTS.md";
    ".claude/CLAUDE.md".source = live "agents/config/AGENTS.md";
    ".claude/mcp".source = live "claude/config/mcp";
    # Claude Code rewrites settings.json from /config and permission prompts.
    ".claude/settings.json".source = live "claude/config/settings.json";

    ".gitconfig".source = ../packages/git/config/.gitconfig;
    ".gitignore".source = ../packages/git/config/dot-gitignore;
    ".tmux.conf".source = ../packages/tmux/config/.tmux.conf;
    ".tmux.conf.local".source = ../packages/tmux/config/.tmux.conf.local;
    ".local/scripts".source = ../packages/bin/config/.local/scripts;
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    ".skhdrc".source = ../packages/skhd/config/.skhdrc;
    ".finicky.js".source = "${private}/finicky/.finicky.js";
  };

  xdg.configFile = {
    "nvim".source = live "nvim/config/.config/nvim";
    "ghostty".source = live "ghostty/config/.config/ghostty";

    # opencode keeps node_modules and state next to its config, so link files, not the directory.
    "opencode/opencode.json".source = live "opencode/config/opencode.json";
    "opencode/tui.json".source = live "opencode/config/tui.json";
    "opencode/opencode-notifier.json".source = live "opencode/config/opencode-notifier.json";
    "opencode/agents".source = live "opencode/config/agents";
    "opencode/AGENTS.md".source = live "agents/config/AGENTS.md";

    "kitty".source = ../packages/kitty/config/.config/kitty;
    # Watson writes frames and state next to its config, so link only the config file.
    "watson/config".source = ../packages/watson/config/.config/watson/config;

    # The whole directory, not the file: stow left ~/.config/zsh as a link into the
    # submodule, and home-manager must replace that link rather than write through it.
    "zsh".source = "${private}/zsh/.config/zsh";
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    "aerospace".source = live "aerospace/config/.config/aerospace";
    "sketchybar".source = live "sketchybar/config/.config/sketchybar";
    # Karabiner rewrites karabiner.json and keeps backups beside it.
    "karabiner".source = live "karabiner/config/.config/karabiner";
  }
  # Work identities and URL rewrites, included by .gitconfig.
  // lib.mapAttrs' (
    name: _: lib.nameValuePair "git/${name}" { source = "${privateGitDir}/${name}"; }
  ) (builtins.readDir privateGitDir);
}
