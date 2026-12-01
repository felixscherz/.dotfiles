# Login environment and interactive zsh, in place of .zprofile, zprofile.d and antigen.
{ config, pkgs, ... }:
{
  home.sessionVariables = {
    XDG_CONFIG_HOME = config.xdg.configHome;
    EDITOR = "nvim";
    MANPAGER = "nvim +Man!";
    WATSON_DIR = "${config.xdg.configHome}/watson";
    PIPX_HOME = "${config.home.homeDirectory}/.local/share/pipx";
    PIP_REQUIRE_VIRTUALENV = "true";
    BUN_INSTALL = "${config.home.homeDirectory}/.bun";
    HOMEBREW_NO_ENV_HINTS = "1";

    # Homebrew paths, until llvm and openjdk@21 move to nixpkgs.
    JAVA_HOME = "/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home";
    LDFLAGS = "-L/opt/homebrew/opt/llvm/lib";
    CPPFLAGS = "-I/opt/homebrew/opt/llvm/include";
    CC = "/opt/homebrew/opt/llvm/bin/clang";
  };

  # Ahead of the Nix profiles: tools that install themselves into the home directory.
  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.local/scripts"
    "$HOME/.cargo/bin"
    "$HOME/go/bin"
    "$HOME/.bun/bin"
    "$HOME/.opencode/bin"
    "$HOME/.local/share/sonarqube-cli/bin"
    "/Applications/kitty.app/Contents/MacOS"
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
      plugins = [
        "git"
        "pip"
        "jsontools"
        "web-search"
      ];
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
      cdfd = "change_directory_fuzzy";
      gitroot = "cd $(git rev-parse --show-toplevel)";
      python = "python3";
      pip = "pip3";
      nvimty = "NVIM_USE_TY=1 nvim";
    };

    # Completion functions that tools drop into ~/.zfunc (e.g. rctx), found by compinit.
    completionInit = ''
      fpath+=~/.zfunc
      autoload -U compinit && compinit
    '';

    initContent = ''
      # zsh-vi-mode rebinds keys when it starts, so bind history search after it.
      zvm_after_init_commands+=(
        "bindkey '^[[A' history-substring-search-up"
        "bindkey '^[[B' history-substring-search-down"
      )
      HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
      zstyle ':history-substring-search:highlight' found 'fg=green,bold'
      unsetopt autocd

      # Node.js versions per project, from .node-version / .nvmrc.
      export FNM_DIR="$XDG_CONFIG_HOME/fnm"
      eval "$(fnm env --use-on-cd --shell zsh)"

      [ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

      bw-init() {
        if [ -z "$BW_SESSION" ]; then
          export BW_SESSION=$(bw unlock --raw)
        else
          echo "Bitwarden session already set!"
        fi
      }

      change_directory_fuzzy() {
        local new_dir
        new_dir=$(find * -type d -maxdepth 4 | fzf)
        [ -n "$new_dir" ] && cd "$new_dir"
      }

      # Go to the worktree that has a PR's branch checked out, or check the PR out here.
      # Avoids "already checked out at ..." errors when an agent's worktree holds the branch.
      prco() {
        local branch wt
        branch=$(gh pr view "$1" --json headRefName -q .headRefName) || return
        wt=$(git worktree list --porcelain | awk -v b="refs/heads/$branch" \
          '/^worktree /{p=substr($0,10)} $0=="branch "b{print p}')
        if [[ -n $wt ]]; then cd "$wt"; else gh pr checkout "$1"; fi
      }

      fws_to_form_data() {
        jq '. | to_entries | map("-F \(.key)=\(.value)") | .[]' -r
      }

      # Work-specific shell config from the private flake input.
      [[ -r ~/.config/zsh/private.zsh ]] && source ~/.config/zsh/private.zsh
    '';
  };
}
