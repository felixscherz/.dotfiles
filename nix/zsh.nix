# Login environment and interactive zsh: generates .zshenv, .zprofile and .zshrc.
# Shell functions live in packages/zsh/config/functions.zsh.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  home.sessionVariables = {
    XDG_CONFIG_HOME = config.xdg.configHome;
    EDITOR = "nvim";
    MANPAGER = "nvim +Man!";
    WATSON_DIR = "${config.xdg.configHome}/watson";
    PIP_REQUIRE_VIRTUALENV = "true";
    HOMEBREW_NO_ENV_HINTS = "1";
    # Nix's Node lives in the read-only store, so global npm installs go here.
    NPM_CONFIG_PREFIX = "${config.home.homeDirectory}/.local/share/npm";
  };

  # Ahead of the Nix profiles: tools that install themselves into the home directory.
  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.local/scripts"
    "$HOME/.local/share/npm/bin"
    "$HOME/.cargo/bin"
    "$HOME/go/bin"
    "$HOME/.opencode/bin"
    "$HOME/.local/share/sonarqube-cli/bin"
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
    "/Applications/Obsidian.app/Contents/MacOS"
  ];

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    historySubstringSearch = {
      enable = true;
      searchUpKey = "^[[A";
      searchDownKey = "^[[B";
    };
    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [ "git" ];
    };
    plugins = [
      {
        name = "zsh-vi-mode";
        src = pkgs.zsh-vi-mode;
        file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
      }
    ];

    shellAliases = {
      man = "MANWIDTH=$((COLUMNS > 120 ? 120 : COLUMNS)) man";
      gitroot = "cd $(git rev-parse --show-toplevel)";
      python = "python3";
      pip = "pip3";
      # Separate Brave instance without GPU acceleration, so Netflix DRM plays while DisplayLink runs.
      brave-netflix = "open -na \"Brave Browser\" --args --user-data-dir=\"$HOME/.brave-netflix\" --disable-gpu https://www.netflix.com";
    };

    history = {
      size = 100000;
      save = 100000;
      # Record when each command ran.
      extended = true;
    };

    initContent = lib.mkMerge [
      # Before oh-my-zsh runs compinit: completion functions that tools drop into
      # ~/.zfunc (e.g. rctx). home-manager ignores completionInit when oh-my-zsh is on.
      (lib.mkOrder 550 ''
        fpath+=(~/.zfunc)
      '')
      ''
        # zsh-vi-mode rebinds keys when it starts, so bind history search after it.
        zvm_after_init_commands+=(
          "bindkey '^[[A' history-substring-search-up"
          "bindkey '^[[B' history-substring-search-down"
        )
        HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
        zstyle ':history-substring-search:highlight' found 'fg=green,bold'
        unsetopt autocd

        source ~/.local/share/zsh/functions.zsh

        # Work-specific shell config from the private repo.
        [[ -r ~/.config/zsh/private.zsh ]] && source ~/.config/zsh/private.zsh
      ''
    ];
  };
}
