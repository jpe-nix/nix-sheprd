# Builds a Home Manager configuration with this flake's module and the given settings.
{ inputs, pkgs }:
programs:
inputs.home-manager.lib.homeManagerConfiguration {
  inherit pkgs;
  modules = [
    inputs.self.homeManagerModules.default
    {
      home = {
        username = "test";
        homeDirectory = if pkgs.stdenv.hostPlatform.isDarwin then "/Users/test" else "/home/test";
        stateVersion = pkgs.lib.trivial.release;
      };
      inherit programs;
    }
  ];
}
