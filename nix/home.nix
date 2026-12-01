# User environment: command-line tools, pinned by flake.lock.
{ pkgs, user, ... }:
{
  imports = [
    ./dotfiles.nix
    ./zsh.nix
  ];

  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "26.05";

  # Sets JAVA_HOME.
  programs.java = {
    enable = true;
    package = pkgs.jdk21;
  };

  home.packages = with pkgs; [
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
    duti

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
    uv
    nodejs_24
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
    # Not started as services: neither was running under Homebrew.
    # Enable with services.syncthing (home-manager) or services.sketchybar (nix-darwin).
    syncthing
    sketchybar
    watson
    bitwarden-cli
    llama-cpp
  ];
}
