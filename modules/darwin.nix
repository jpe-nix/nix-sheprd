{ inputs }:
{
  config,
  lib,
  options,
  ...
}:
{
  options.programs.sheprd.enable = lib.mkEnableOption "Sheprd from its official Homebrew cask, which installs Sheprd.app and the `sheprd` command";
  config = lib.mkIf config.programs.sheprd.enable (
    lib.mkMerge [
      {
        homebrew = {
          enable = true;
          taps = [ "sheprd-labs/tap" ];
          casks = [ "sheprd-labs/tap/sheprd" ];
        };
      }
      # With nix-homebrew's immutable taps, the tap must come from a locked
      # source; hosts without nix-homebrew keep tapping it through brew bundle.
      (lib.optionalAttrs (options ? nix-homebrew) {
        nix-homebrew.taps."sheprd-labs/homebrew-tap" = inputs.sheprd-tap;
      })
    ]
  );
}
