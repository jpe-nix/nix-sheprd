{ inputs }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkOption types;
  cfg = config.programs.sheprd;
  toml = pkgs.formats.toml { };
  # The pinned generators carry mkImpureConfigMerger; the caller's Home Manager may not.
  generators = import (inputs.home-manager-src + "/modules/lib/generators.nix") { inherit lib; };

  nullable =
    type: example: description:
    mkOption {
      type = types.nullOr type;
      default = null;
      inherit example description;
    };
  section =
    options: description:
    mkOption {
      type = types.submodule {
        freeformType = toml.type;
        inherit options;
      };
      default = { };
      inherit description;
    };
  fontOptions = name: {
    family =
      nullable types.str "JetBrainsMono Nerd Font"
        "Font family for the ${name}. It must be installed locally; null uses the platform default.";
    size = nullable (types.numbers.between 8 48) 13 "Font size for the ${name}, in logical pixels.";
    fallback =
      nullable (types.addCheck (types.listOf types.str) (l: builtins.length l <= 8))
        [ "Symbols Nerd Font Mono" ]
        "Fallback font families for the ${name}, at most 8. An empty list turns off the automatic Nerd Font fallback.";
  };

  # Drop unset typed options and the empty tables they leave behind.
  clean =
    value:
    if builtins.isAttrs value then
      lib.filterAttrs (_: v: v != null && v != { }) (lib.mapAttrs (_: clean) value)
    else
      value;
  rendered = clean cfg.settings;
in
{
  options.programs.sheprd = {
    enable = lib.mkEnableOption "Sheprd. On Linux this installs its package; on macOS use the nix-darwin module";
    package = lib.mkOption {
      type = types.package;
      default = inputs.sheprd.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "sheprd.packages.\${system}.default";
      description = "The Sheprd package installed on Linux.";
    };
    settings = mkOption {
      type = types.submodule {
        freeformType = toml.type;
        options = {
          theme =
            nullable types.str "light:Catppuccin Latte,dark:Catppuccin Mocha"
              "Color scheme: a built-in or Ghostty theme name, a path, a light/dark pair, or \"Follow Herdr\".";
          favorite_themes = nullable (types.listOf types.str) [
            "Nord"
          ] "Themes starred in the color scheme picker.";
          contrast = nullable (types.enum [
            "standard"
            "high"
          ]) "high" "How far the app's own colors stand off the background.";
          accent =
            nullable types.str "theme"
              "Where the app's accent color comes from, such as \"theme\" or \"system\".";
          language =
            nullable types.str "system"
              "Language of the app's own text: \"system\" or a BCP 47 tag.";
          layout =
            nullable types.str "compact-rounded"
              "Sidebar layout, such as \"normal\", \"comfortable\" or \"compact\", with an optional \"-rounded\" suffix, or \"superset\", \"orca\", \"minimal\" or \"devices\".";
          tab_layout =
            nullable types.str "pills"
              "Tab strip style, such as \"classic\", \"pills\", \"outline\", \"underline\", \"cards\", \"curved\" or \"compact\".";
          agents_placement = nullable types.str "nested" "Where agents appear in the sidebar.";
          sidebar_load = nullable types.str "detailed" "How much system load the sidebar shows.";
          status_icons = nullable types.str "dots" "Style of agent status icons.";
          edge_rail = nullable types.bool true "Whether to show the edge rail.";
          show_network_quality = nullable types.bool true "Whether to show network quality.";
          confirm_close_tab = nullable types.bool false "Ask before closing a tab.";
          confirm_close_pane = nullable types.bool false "Ask before closing a pane.";
          confirm_close_workspace = nullable types.bool false "Ask before closing a workspace.";
          smooth_scroll = nullable types.bool false "Smooth scrolling in terminals.";
          focus_follows_mouse = nullable types.bool false "Focus the pane under the mouse.";
          option_as_alt = nullable types.str "auto" "How the macOS Option key maps to Alt.";
          open_links_in = nullable types.str "system" "Where links open.";
          editor_command = nullable types.str "hx {file}:{line}" "Command that opens a file at a line.";
          terminal = section (
            fontOptions "terminal"
            // {
              line_height = nullable types.number 1.3 "Terminal line height, as a multiple of the font size.";
            }
          ) "Terminal font and other terminal settings.";
          ui = section (fontOptions "interface") "Interface font settings.";
          sidebar = section (fontOptions "sidebar") "Sidebar font and spacing settings.";
          tabs = section (fontOptions "tab strip") "Tab strip font settings.";
          notifications = section {
            enabled = nullable types.bool true "Show in-app toasts. Unset follows Herdr's shared setting.";
            delay_seconds = nullable (types.ints.between 0 3600) 1 "Seconds to wait before a toast appears.";
            position = nullable (types.enum [
              "top-left"
              "top-right"
              "bottom-left"
              "bottom-right"
            ]) "bottom-right" "Corner where toasts appear.";
            finished =
              nullable types.bool true
                "Post \"finished\" toasts and system notifications at the end of each agent turn.";
          } "Notification settings. Each set key overrides Herdr's shared setting on its own.";
          sound = section {
            volume = nullable (types.ints.between 0 100) 60 "Volume of agent sounds, in percent.";
          } "Sound settings. Herdr decides whether sounds play.";
          updates = section {
            channel = nullable (types.enum [
              "stable"
              "beta"
            ]) "stable" "Which releases the in-app updater offers.";
          } "Updater settings.";
          keybindings = mkOption {
            type = types.attrsOf (types.either types.str (types.listOf types.str));
            default = { };
            example = {
              new_tab = "cmd-t";
              increase_font_size = [
                "cmd-="
                "cmd-+"
              ];
            };
            description = "Native shortcuts: a command name mapped to one keystroke or a list.";
          };
        };
      };
      default = { };
      example = lib.literalExpression ''
        {
          theme = "Nord";
          layout = "compact";
          terminal = {
            family = "JetBrainsMono Nerd Font";
            size = 14;
          };
          notifications.finished = false;
          status_bar.usage = "compact";
        }
      '';
      description = ''
        Sheprd settings, merged into {file}`$XDG_CONFIG_HOME/herdr/config-gpui.local.toml`
        on activation. Any Sheprd key is accepted; the common ones are typed.
        The file stays a writable regular file: changes made in Sheprd's
        Settings are kept, and declared values win on the next activation.
        Removing a declaration does not remove it from the file. Empty settings
        leave the file unmanaged. This works on every platform without
        `enable`, because on macOS the app is installed at the nix-darwin level.
        Values are stored in the Nix store and must not contain secrets.
      '';
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = !pkgs.stdenv.hostPlatform.isDarwin;
          message = "On macOS, import nix-sheprd.darwinModules.default and enable programs.sheprd at the nix-darwin system level, outside home-manager.users.";
        }
      ];
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ cfg.package ];
    })
    (lib.mkIf (rendered != { }) {
      home.activation.sheprdSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] (
        generators.mkImpureConfigMerger {
          inherit pkgs;
          format = "toml";
          empty = "{}";
          jqOperation = "$dynamic * $static";
          path = "${config.xdg.configHome}/herdr/config-gpui.local.toml";
          staticSettings = toml.generate "sheprd-settings.toml" rendered;
          mode = "600";
        }
      );
    })
  ];
}
