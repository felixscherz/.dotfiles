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
    # Work-specific overlay, kept out of this public repo.
    # Not read yet: dotfiles are still linked by stow from the submodule.
    private = {
      url = "git+ssh://git@github.com/felixscherz/private.git?ref=main";
      flake = false;
    };
  };

  outputs =
    {
      nix-darwin,
      home-manager,
      private,
      ...
    }:
    let
      user = "felixscherz";
    in
    {
      darwinConfigurations.macbook = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = { inherit user private; };
        modules = [
          ./nix/darwin.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit user private; };
            home-manager.users.${user} = import ./nix/home.nix;
          }
        ];
      };
    };
}
