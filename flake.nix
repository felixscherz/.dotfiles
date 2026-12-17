{
  description = "Felix's machines: nix-darwin system, home-manager user environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # opencode in an isolated profile; installed as the `opencode` command too.
    ocenv = {
      url = "github:felixscherz/ocenv";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Work-specific overlay, kept out of this public repo.
    private = {
      url = "git+ssh://git@github.com/felixscherz/private.git?ref=main";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      nix-darwin,
      home-manager,
      ocenv,
      private,
      ...
    }:
    let
      user = "felixscherz";
    in
    {
      darwinConfigurations.macbook = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = { inherit user ocenv private; };
        modules = [
          ./nix/darwin.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            # Move aside real files home-manager would replace. Symlinks are not moved:
            # a differing one, such as a leftover stow link, fails activation.
            home-manager.backupFileExtension = "before-home-manager";
            home-manager.extraSpecialArgs = { inherit user ocenv private; };
            home-manager.users.${user} = import ./nix/home.nix;
          }
        ];
      };

      # Linux machines without NixOS: standalone home-manager, same user environment.
      homeConfigurations.linux = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          system = "x86_64-linux";
          config.allowUnfree = true;
        };
        extraSpecialArgs = { inherit user ocenv private; };
        modules = [
          ./nix/home.nix
          { programs.home-manager.enable = true; }
        ];
      };
    };
}
