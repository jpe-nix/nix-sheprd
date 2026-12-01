{ inputs, pkgs }:
let
  home = import ./home.nix { inherit inputs pkgs; };
  empty = home { };
  # Home Manager throws on a failed assertion as soon as config is read.
  enabled = builtins.tryEval (home { sheprd.enable = true; }).config.home.packages;
in
assert !empty.config.programs.sheprd.enable;
assert !(builtins.hasAttr "sheprdSettings" empty.config.home.activation);
assert enabled.success == pkgs.stdenv.hostPlatform.isLinux;
pkgs.runCommand "sheprd-defaults-check" { } "touch $out"
