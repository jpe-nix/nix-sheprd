{
  description = "Declarative Nix packages and modules for Sheprd, a desktop client for Herdr terminal servers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Pinned for lib.hm.generators.mkImpureConfigMerger, which older Home
    # Manager releases lack.
    home-manager-src = {
      url = "github:nix-community/home-manager/095fef2f265c3c0da4fe315efba8f8a04495ab34";
      flake = false;
    };
    nix-devenv = {
      url = "github:dryvist/nix-devenv?ref=v0";
      inputs.channels.inputs.nixpkgs.follows = "nixpkgs";
      inputs.channels.inputs.nixpkgs-unstable.follows = "nixpkgs";
    };
    sheprd = {
      url = "github:sheprd-labs/sheprd";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Homebrew tap for the Sheprd cask, locked for nix-homebrew hosts.
    sheprd-tap = {
      url = "github:sheprd-labs/homebrew-tap";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      flake-parts,
      nix-devenv,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ];
      imports = [ nix-devenv.flakeModules.nix ];
      flake = {
        homeManagerModules.default = import ./modules/home-manager.nix { inherit inputs; };
        homeModules.default = self.homeManagerModules.default;
        darwinModules.default = import ./modules/darwin.nix { inherit inputs; };
      };
      perSystem =
        { pkgs, config, ... }:
        {
          packages = pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
            default = inputs.sheprd.packages.${pkgs.stdenv.hostPlatform.system}.default;
          };
          devShells.default = pkgs.mkShell {
            inputsFrom = [ config.pre-commit.devShell ];
          };
          checks = {
            darwin = import ./checks/darwin.nix { inherit inputs pkgs; };
            defaults = import ./checks/defaults.nix { inherit inputs pkgs; };
            settings = import ./checks/settings.nix { inherit inputs pkgs; };
          };
        };
    };
}
