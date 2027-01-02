{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkEnableOption
    mapAttrs
    optionals
    optionalAttrs
    ;
  inherit (config.nix-styles) colors;

  cfg = config.dro1dSystems.applications.anyrun;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.applications.anyrun.enable = mkEnableOption "Enable and setup Anyrun";

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      anyrun
    ];

    home-manager.users = mapAttrs (_username: _u: {
      programs.anyrun = {
        enable = true;
        config = {
          x = {
            fraction = 0.5;
          };
          y = {
            fraction = 0.25;
          };
          width = {
            fraction = 0.6;
          };
          height = {
            fraction = 0.06;
          };

          hideIcons = false;
          hidePluginInfo = true;

          ignoreExclusiveZones = false;
          layer = "overlay";
          closeOnClick = true;

          showResultsImmediately = false;
          maxEntries = 10;

          plugins = [
            "${pkgs.anyrun}/lib/libapplications.so"
            "${pkgs.anyrun}/lib/libwebsearch.so"
            "${pkgs.anyrun}/lib/libshell.so"
            "${pkgs.anyrun}/lib/libnix_run.so"

          ]
          ++ optionals config.dro1dSystems.applications.qutebrowser.enable [
            "${
              inputs.dro1d-anyrun-plugins.packages.${pkgs.stdenv.hostPlatform.system}.bookmarks-launcher
            }/lib/libbookmarks_launcher.so"
          ]
          ++ optionals config.dro1dSystems.tools.tmux.enable [
            "${
              inputs.dro1d-anyrun-plugins.packages.${pkgs.stdenv.hostPlatform.system}.tmuxinator-launcher
            }/lib/libtmuxinator_launcher.so"
          ];
        };

        extraCss = ''
          @define-color accent ${colors.hex.color5};
          @define-color bg-color rgba(${colors.inner.rgb.background},0.95);
          @define-color fg-color ${colors.hex.foreground};
          @define-color desc-color rgba(${colors.inner.rgb.foreground},0.8);

          ${builtins.readFile ./anyrun.css}
        '';

        extraConfigFiles = {
          "applications.ron".text = ''
            Config(
              desktop_actions: false,

              max_entries: 5,

              hide_description: true,

              // A command to preprocess the command from the desktop file. The commands should take arguments in this order:
              // command_name <term|no-term> <command>
              // preprocess_exec_script: Some("/home/user/.local/share/anyrun/preprocess_application_command.sh")

              terminal: Some(Terminal(
                command: "kitty",
                args: "{}",
              )),
            )
          '';

          "websearch.ron".text = ''
            Config(
              prefix: "?",
              engines: [
                Google,
                Custom(
                  name: "nixpkgs-unstable",
                  url: "search.nixos.org/packages?channel=unstable&query={}"
                )
              ]
            )
          '';

          "shell.ron".text = ''
            Config(
              prefix: ":sh",
              shell: bash,
            )
          '';

          "nix-run.ron".text = ''
            Config(
              prefix: ":nr",
              allow_unfree: true,
              channel: "nixpkgs-unstable",
              max_entries: 3,
            )
          '';
        }
        // optionalAttrs config.dro1dSystems.applications.qutebrowser.enable {
          "bookmarks-launcher.ron".text = ''
            Config(
              prefix: ":b",
              max_entries: 10,

              bookmarks_file: "~/.config/qutebrowser/bookmarks/urls"
            )
          '';
        }
        // optionalAttrs config.dro1dSystems.tools.tmux.enable {
          "tmuxinator-launcher.ron".text = ''
            Config(
              prefix: ":t",
              max_entries: 10,

              directories: [
                (
                  path: "$PROJECTS",
                  depth: 1,
                ),
                (
                  path: "$FLAKE",
                  depth: 0,
                ),
              ],
            )
          '';
        };
      };

    }) users;
  };
}
