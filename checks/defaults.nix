{ inputs, pkgs }:
let
  inherit (pkgs) lib;
  home = import ./home.nix { inherit inputs pkgs; };
  baseline = inputs.home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [
      {
        home = {
          username = "test";
          homeDirectory = if pkgs.stdenv.hostPlatform.isDarwin then "/Users/test" else "/home/test";
          stateVersion = lib.trivial.release;
        };
      }
    ];
  };
  # Everything a module can change in a user environment besides its packages.
  effects = configuration: {
    files = builtins.attrNames configuration.config.home.file;
    activation = builtins.attrNames configuration.config.home.activation;
    sessionVariables = builtins.attrNames configuration.config.home.sessionVariables;
    systemd = builtins.attrNames configuration.config.systemd.user.services;
    launchd = builtins.attrNames configuration.config.launchd.agents;
  };
  packages = configuration: map lib.getName configuration.config.home.packages;
  added = configuration: lib.subtractLists (packages baseline) (packages configuration);
  empty = home { };
  disabled = home { sheprd.settings.layout = "compact"; };
  enabled = home { sheprd.enable = true; };
in
assert !empty.config.programs.sheprd.enable;
assert effects empty == effects baseline && packages empty == packages baseline;
assert effects disabled == effects baseline && packages disabled == packages baseline;
assert effects enabled == effects baseline;
assert builtins.length (added enabled) == (if pkgs.stdenv.hostPlatform.isLinux then 1 else 0);
assert pkgs.stdenv.hostPlatform.isLinux || enabled.config.programs.sheprd.package == null;
pkgs.runCommand "sheprd-defaults-check" { } "touch $out"
