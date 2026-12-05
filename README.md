# nix-sheprd

Nix packages and modules for [Sheprd](https://sheprd.org), an independent,
open-source desktop client for Herdr terminal servers.

[![Nix validation][validation-badge]][validation-runs]
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

[validation-badge]: https://github.com/jpe-nix/nix-sheprd/actions/workflows/ci-gate.yml/badge.svg
[validation-runs]: https://github.com/jpe-nix/nix-sheprd/actions/workflows/ci-gate.yml

This flake is not made or endorsed by the Sheprd or Herdr projects. It only
installs and configures Sheprd. It does not install Herdr.

## Installation

Add the flake input, pinned to the current major version:

```nix
inputs.nix-sheprd.url = "github:jpe-nix/nix-sheprd?ref=v0";
```

On macOS, import the nix-darwin module. It declares the official
`sheprd-labs/tap/sheprd` Homebrew cask, which installs `Sheprd.app` and the
`sheprd` command. With nix-homebrew, the tap comes from a locked flake input.

```nix
{ inputs, ... }:
{
  imports = [ inputs.nix-sheprd.darwinModules.default ];
  programs.sheprd.enable = true;
}
```

On Linux, enable it in Home Manager, which installs Sheprd's own package:

```nix
{ inputs, ... }:
{
  imports = [ inputs.nix-sheprd.homeManagerModules.default ];
  programs.sheprd.enable = true;
}
```

## Usage

Declare settings in Home Manager on any platform. `programs.sheprd.settings`
works without `programs.sheprd.enable`, because on macOS the app is installed
at the nix-darwin level.

```nix
{ inputs, ... }:
{
  imports = [ inputs.nix-sheprd.homeManagerModules.default ];
  programs.sheprd.settings = {
    theme = "light:Catppuccin Latte,dark:Catppuccin Mocha";
    layout = "compact-rounded";
    terminal = {
      family = "JetBrainsMono Nerd Font";
      size = 14;
    };
    ui.size = 13;
    notifications.finished = false;
    sound.volume = 60;
    status_bar.usage = "compact";
  };
}
```

## Settings behavior

- Activation merges the settings into
  `$XDG_CONFIG_HOME/herdr/config-gpui.local.toml`, Sheprd's override file.
- The file stays a writable regular file. Sheprd refuses a settings file that
  is a Nix store symlink.
- Changes you make in Sheprd's Settings are kept. Declared values win on the
  next activation. Removing a declaration does not remove it from the file.
- Empty settings leave the file unmanaged.
- Common keys are typed: theme, layout, fonts (`terminal`, `ui`, `sidebar`,
  `tabs`), notifications, sound, updates, and key bindings. Any other Sheprd
  key is accepted as is.
- Some settings are shared with Herdr. Sheprd follows Herdr's value until you
  set its own copy here. Each key you set overrides Herdr's on its own.
- Sheprd's Settings page can also edit Herdr's own `config.toml`. If Home
  Manager manages that file, keep it writable, or Sheprd reports it as
  unavailable.
- Values are stored in the Nix store and must not contain secrets.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Run `nix fmt` and `nix flake check`
before you submit a change.

## License

[MIT](LICENSE)

---

Documentation: <https://docs.jacobpevans.com>
