{ config, lib, pkgs, hostName, ... }:
let
  cfg = config.dro1dSystems.loginManagers;
in
{
  options.dro1dSystems.loginManagers = {
    backend = lib.mkOption {
      type = lib.types.enum [ "none" "tuigreet" "ly" ];
      default = "none";
      description = "Active login manager backend.";
    };

    autoLogin = {
      enable = lib.mkEnableOption "automatic login on boot";
      user = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Username to automatically log in on boot.";
      };
    };

    ly = {
      animation = lib.mkOption {
        type = lib.types.enum [ "none" "doom" "matrix" "colormix" "durdraw" ];
        default = "none";
        description = "Background animation mode for ly.";
      };

      durFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Path to a custom .dur ASCII/ANSI art file in the Nix store.";
      };
    };

    tuigreet = {
      greeting = lib.mkOption {
        type = lib.types.str;
        default = "Login to: ${hostName}";
        description = "Greeting banner shown at the top of tuigreet.";
      };

      primaryOutput = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "eDP-1";
        description = "DRM connector name to size tuigreet's TTY resolution to.";
      };

      defaultSessionCommand = lib.mkOption {
        type = lib.types.str;
        default = if (config.dro1dSystems.desktop.wm.hyprland.enable && config.dro1dSystems.desktop.wm.hyprland.uwsm.enable) then "uwsm start hyprland.desktop" else "";
        description = "--cmd arg and greetd autoLogin default session.";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf (cfg.backend == "none") {
      services.getty.autologinUser = cfg.autoLogin.user;
    })

    (lib.mkIf (cfg.backend == "tuigreet") (
      let
        tuigreetConfig = (pkgs.formats.toml { }).generate "tuigreet.toml" (
          lib.optionalAttrs (cfg.tuigreet.primaryOutput != null) {
            outputs = [
              {
                name = cfg.tuigreet.primaryOutput;
                primary = true;
              }
            ];
          }
        );

        tuigreetArgs = lib.concatStringsSep " " [
          "--config ${tuigreetConfig}"
          "--time"
          "--asterisks"
          "--user-menu"
          "--remember"
          "--remember-user-session"
          "--greeting ${lib.escapeShellArg cfg.tuigreet.greeting}"
          "--sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions"
          "--xsessions ${config.services.displayManager.sessionData.desktops}/share/xsessions"
          "--cmd '${cfg.tuigreet.defaultSessionCommand}'" # default session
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
          // lib.optionalAttrs (cfg.autoLogin.enable && cfg.autoLogin.user != "") {
            initial_session = {
              user = cfg.autoLogin.user;
              command = cfg.tuigreet.defaultSessionCommand;
            };
          };
        };

        # Prevent kernel log messages from corrupting the tuigreet TUI
        boot.kernelParams = [ "console=tty1" "loglevel=3" ];
        systemd.services.greetd.serviceConfig = {
          Type = "idle";
          StandardInput = "tty";
          StandardOutput = "tty";
          StandardError = "journal";
          TTYReset = true;
          TTYVHangup = true;
          TTYVTDisallocate = true;
        };
      }
    ))

    (lib.mkIf (cfg.backend == "ly") {
      services.displayManager = {
        ly = {
          enable = true;
          settings = {
            load = true;
            save = true;
            asterisk = "*";
            animation = cfg.ly.animation;
          }
          // lib.optionalAttrs (cfg.ly.durFile != null) {
            dur_file_path = "${cfg.ly.durFile}";
          };
        };

        autoLogin = lib.mkIf (cfg.autoLogin.enable && cfg.autoLogin.user != "") {
          enable = true;
          user = cfg.autoLogin.user;
        };
      };
    })
  ];
}
