# Repository guidance

- This flake packages and configures Sheprd only. Sheprd is an independent
  client for Herdr terminal servers; do not add Herdr packages, services, or
  options here.
- Everything stays disabled or unmanaged unless a consumer enables or declares
  it.
- Keep user settings, host details, and credentials consumer-owned. Values
  serialized into Nix store paths must not contain secrets.
- Write Sheprd settings through Home Manager's native config merger. Do not
  replace a settings file with a Nix store symlink: Sheprd refuses one.
- Use the flake's `nix-devenv` formatting and lint profile. Do not add
  duplicate hook or lint configuration.
- Run `nix fmt` and `nix flake check` for changes to repository sources or
  examples. Keep generated outputs and machine-specific files out of the
  repository.
