# System-level macOS configuration: Nix itself, fonts, and Homebrew.
{ pkgs, user, ... }:
{
  system.stateVersion = 6;
  system.primaryUser = user;
  users.users.${user}.home = "/Users/${user}";

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  # nix-darwin manages /etc/nix/nix.conf from here on.
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [ user ];
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
  };

  # Homebrew after the Nix profiles, so Nix-managed tools win.
  environment.systemPath = [
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
  ];

  # home-manager sets up completion and the prompt for the user's zsh.
  programs.zsh.enableCompletion = false;
  programs.zsh.promptInit = "";

  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  # GUI apps stay with Homebrew: nix-darwin owns the list, brew installs and updates.
  homebrew = {
    enable = true;
    # "none" leaves undeclared formulae and casks alone.
    # Switch to "zap" once these lists are complete.
    onActivation.cleanup = "none";
    taps = [
      "nikitabobko/tap"
      "jackielii/tap"
      "felixkratz/formulae"
    ];
    # Formulae that stay with Homebrew for now:
    # sketchybar, syncthing and podman run as brew services or machines,
    # and llvm and openjdk@21 are referenced by /opt/homebrew paths in zprofile.d.
    brews = [
      "felixkratz/formulae/sketchybar"
      "syncthing"
      "podman"
      "llvm"
      "openjdk@21"
    ];
    casks = [
      "nikitabobko/tap/aerospace"
      "jackielii/tap/skhd-zig"
      "android-commandlinetools"
      "android-platform-tools"
      "bitwarden"
      "brave-browser"
      "calibre"
      "capcut"
      "chatgpt"
      "claude"
      "claude-code"
      "discord"
      "finicky"
      "firefox"
      "font-fontawesome"
      "gcloud-cli"
      "ghostty"
      "google-chrome"
      "google-drive"
      "handy"
      "hoppscotch"
      "jsonschema"
      "karabiner-elements"
      "lm-studio"
      "obs"
      "obsidian"
      "ollama-app"
      "podman-desktop"
      "slippi-dolphin"
      "sonarqube-cli"
      "spotify"
      "tailscale-app"
      "visual-studio-code"
    ];
  };
}
