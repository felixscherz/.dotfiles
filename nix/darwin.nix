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

  # Settings changed from the macOS defaults on this machine.
  system.defaults = {
    dock.autohide = true;
    dock.tilesize = 36;
    NSGlobalDomain.AppleInterfaceStyle = "Dark";
    NSGlobalDomain._HIHideMenuBar = false;
    finder.FXPreferredViewStyle = "Nlsv";
  };

  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  # GUI apps stay with Homebrew: nix-darwin owns the list, brew installs and updates.
  homebrew = {
    enable = true;
    # Uninstall formulae and casks not listed here, and remove their app data.
    onActivation.cleanup = "zap";
    taps = [
      "nikitabobko/tap"
      "jackielii/tap"
      "sourcemeta/apps"
      "stablyai/orca"
      # Own tap (yaait); nothing installed from it, kept so cleanup does not untap it.
      "felixscherz/tap"
    ];
    # podman manages its VM through Homebrew's vfkit and gvproxy.
    # ollama and tailscale: CLIs next to their app casks.
    brews = [
      "podman"
      "ollama"
      "tailscale"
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
      "sourcemeta/apps/jsonschema"
      "karabiner-elements"
      "lm-studio"
      "obs"
      "obsidian"
      "ollama-app"
      "stablyai/orca/orca"
      "podman-desktop"
      "slippi-dolphin"
      "sonarqube-cli"
      "spotify"
      "t3-code"
      "tailscale-app"
      "visual-studio-code"
    ];
  };
}
