{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    types
    mkEnableOption
    mkOption
    mkIf
    mkMerge
    optionalAttrs
    ;

  cfg = config.dro1dSystems.desktop.loginManagers;
in
{
  options.dro1dSystems.desktop.loginManagers = {
    backend = mkOption {
      type = types.enum [
        "none"
        "tuigreet"
      ];
      default = "none";
      description = "Active login manager backend.";
    };

    autoLogin = {
      enable = mkEnableOption "automatic login on boot";
      user = mkOption {
        type = types.str;
        default = "";
        example = "everdro1d";
        description = "Username to automatically log in on boot.";
      };
    };

    tuigreet = {
      greeting = mkOption {
        type = types.str;
        default = "${config.system.nixos.distroName} ${config.system.nixos.release} (${config.system.nixos.codeName})";
        defaultText = lib.literalExpression "${config.system.nixos.distroName} ${config.system.nixos.release} (${config.system.nixos.codeName})";
        example = "NixOS 27.05 (Axolotl)";
        description = "Greeting banner shown at the top of tuigreet.";
      };

      primaryOutput = mkOption {
        type = with types; nullOr str;
        default = null;
        example = "eDP-1";
        description = "DRM connector name to size tuigreet's TTY resolution to.";
      };

      defaultSessionCommand = mkOption {
        type = types.str;
        default = "";
        description = "--cmd arg and greetd autoLogin default session.";
      };
    };
  };

  config = mkMerge [
    (mkIf (cfg.backend == "none") {
      services.getty.autologinUser = cfg.autoLogin.user;
    })

    (mkIf (cfg.backend == "tuigreet") (
      let
        tuigreetConfig = (pkgs.formats.toml { }).generate "tuigreet.toml" (
          {
            display = {
              show_time = true;
              greeting = cfg.tuigreet.greeting;
              align_greeting = "center";
              issue = false;
            };

            remember = {
              username = true;
              session = false;
              user_session = true;
            };

            user_menu = {
              enabled = true;
              min_uid = 1000;
              max_uid = 30000; # clamp at 30k as nix builders start at 30001
            };

            secret = {
              mode = "characters"; # "hidden" or "characters"
              characters = "*";
            };

            session = {
              sessions_dirs = [
                "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions"
              ];
              xsessions_dirs = [
                "${config.services.displayManager.sessionData.desktops}/share/xsessions"
              ];
              environments = [ ];
            };

            theme = {
              border    = "magenta";
              text      = "brightblue";
              time      = "brightblue";
              container = "black";
              title     = "magenta";
              greet     = "brightblue";
              prompt    = "white";
              input     = "green";
              action    = "magenta";
              button    = "white";
            };
          }
          // optionalAttrs (cfg.tuigreet.primaryOutput != null) {
            outputs = [
              {
                connector = cfg.tuigreet.primaryOutput;
                primary = true;
              }
            ];
          }
        );

        tuigreetArgs = lib.concatStringsSep " " [
          "--config '${tuigreetConfig}'"
          (lib.optionalString (
            cfg.tuigreet.defaultSessionCommand != ""
          ) "--cmd ${cfg.tuigreet.defaultSessionCommand}")
        ];
      in
      {
        services.greetd = {
          enable = true;
          settings = {
            default_session = {
              user = "greeter";
              command = "${lib.getExe pkgs.tuigreet} ${tuigreetArgs}";
            };
          }
          // optionalAttrs (cfg.autoLogin.enable && cfg.autoLogin.user != "") {
            initial_session = {
              user = cfg.autoLogin.user;
              command = cfg.tuigreet.defaultSessionCommand;
            };
          };
        };

        # Prevent kernel log messages from corrupting the tuigreet TUI
        boot.kernelParams = [
          "console=tty1"
          "loglevel=3"
        ];

        systemd.services.greetd.serviceConfig = {
          Type             = "idle";
          StandardInput    = "tty";
          StandardOutput   = "tty";
          StandardError    = "journal";

          TTYReset         = true;
          TTYVHangup       = true;
          TTYVTDisallocate = true;
        };
      }
    ))
  ];
}
