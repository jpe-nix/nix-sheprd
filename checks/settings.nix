{ inputs, pkgs }:
let
  home = import ./home.nix { inherit inputs pkgs; };
  configured = home {
    sheprd = {
      enable = true;
      settings = {
        layout = "compact";
        terminal.size = 14;
        ui.size = 13.5;
        sidebar.gap = 4.0;
        notifications.finished = false;
        status_bar.usage = "compact";
        remove_merged_worktrees = true;
        tab_labels.agent_title = true;
      };
    };
  };
  activation = configured.config.home.activation.sheprdSettings.data;
in
pkgs.runCommand "sheprd-settings-check" { } ''
  script=${pkgs.writeText "activation" activation}
  grep -F config-gpui.local.toml "$script" > /dev/null
  # The merger embeds the generated TOML's store path; read it back.
  static=$(grep -o '/nix/store/[a-z0-9]*-sheprd-settings.toml' "$script" | head -n1)
  cat "$static"
  grep -Fx 'layout = "compact"' "$static"
  grep -Fx 'size = 14' "$static"
  grep -Fx 'size = 13.5' "$static"
  grep -Fx 'finished = false' "$static"
  grep -Fx 'usage = "compact"' "$static"
  grep -Fx 'remove_merged_worktrees = true' "$static"
  grep -Fx '[tab_labels]' "$static"
  grep -Fx 'agent_title = true' "$static"
  # Unset typed options and the tables they would leave behind are dropped.
  ! grep -E '^\[(tabs|sound|updates|keybindings)\]' "$static"
  ! grep -F 'null' "$static"
  substitute "$script" activate --replace-fail ${configured.config.xdg.configHome} "$PWD/config"
  mkdir -p config/herdr
  printf 'undeclared = true\nlayout = "normal"\n' > config/herdr/config-gpui.local.toml
  bash -euo pipefail -c 'errorEcho() { echo "$@" >&2; }; source ./activate'
  grep -Fx 'undeclared = true' config/herdr/config-gpui.local.toml
  grep -Fx 'layout = "compact"' config/herdr/config-gpui.local.toml
  touch "$out"
''
