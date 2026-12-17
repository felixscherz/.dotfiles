# User environment: command-line tools, pinned by flake.lock.
{
  lib,
  pkgs,
  user,
  ocenv,
  ...
}:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  ocenvPkg = ocenv.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [
    ./dotfiles.nix
    ./zsh.nix
  ];

  home.username = user;
  home.homeDirectory = if isDarwin then "/Users/${user}" else "/home/${user}";
  home.stateVersion = "26.05";

  # `opencode` is ocenv, which picks a profile and runs the real opencode from ~/.opencode/bin.
  # ~/.local/bin comes before ~/.opencode/bin on PATH; a link in the profile's bin would not.
  home.file.".local/bin/opencode".source = "${ocenvPkg}/bin/ocenv";

  # Sets JAVA_HOME.
  programs.java = {
    enable = true;
    package = pkgs.jdk21;
  };

  # Runs as a launchd agent on macOS and a systemd user service on Linux,
  # and puts syncthing on PATH.
  services.syncthing.enable = true;

  home.packages =
    with pkgs;
    [
      # shell and core utilities
      curl
      tree
      watch
      parallel
      socat
      mosh
      htop
      btop
      stow
      tmux
      fd
      fzf
      ripgrep
      jq
      csvlens
      hyperfine

      # git
      git
      gh
      glab
      delta
      difftastic
      git-filter-repo

      # editor
      neovim
      tree-sitter
      nil
      nixfmt

      # languages and build tools
      llvm
      llvmPackages.clang-tools
      nodejs_24
      # uv is not here: it installs itself into ~/.local/bin
      # (curl -LsSf https://astral.sh/uv/install.sh | sh), so `uv self update` works.
      # rustup still manages the toolchains in ~/.rustup.
      rustup
      go
      bun
      bazelisk
      cmake
      ninja
      just
      ktlint
      cargo-nextest

      # linters and checks
      pre-commit
      actionlint
      shellcheck
      yamllint
      check-jsonschema
      semgrep
      syft

      # cloud and containers
      awscli2
      aws-nuke
      terraform
      kubectl
      kubernetes-helm
      k9s
      docker-client
      docker-compose
      podman-compose
      frp
      wireguard-tools

      # documents and media
      pandoc
      typst
      treemd
      gifski
      ffmpeg

      # misc
      ocenvPkg
      watson
      bitwarden-cli
      llama-cpp
    ]
    ++ lib.optionals isDarwin [
      duti
      # Not started as a service: it was not running under Homebrew.
      # Enable with services.sketchybar in nix-darwin.
      sketchybar
    ]
    ++ lib.optionals (!isDarwin) [
      # macOS gets these from the Xcode command line tools.
      gcc
      gnumake
    ];
}
