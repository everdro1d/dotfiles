{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.services.hypridle;
  users = config.dro1dSystems.users.users;
in
{
  options.dro1dSystems.services.hypridle = {
    enable = mkEnableOption "Enable and setup hypridle.";
  };

  config = mkIf cfg.enable {
    assertions = [{
      assertion = config.dro1dSystems.desktop.wm.hyprland.enable;
      message = "Error: cant enable ${cfg} - hyprland is not enabled.";
    }];

    environment.systemPackages = [
      pkgs.hypridle
    ];

    home-manager.users = mapAttrs (username: u: {
      services.hypridle = {
        enable = true;

        settings = {
          general = {
            lock_cmd = "loginctl lock-session"; # pidof hyprlock || hyprlock
            before_sleep_cmd = "loginctl lock-session";
            after_sleep_cmd = "hyprctl dispatch dpms on";
          };

          listener = if (config.dro1dSystems.isPortable) then [
            {
              timeout = 150;
              on-timeout = "brightnessctl -s set 10";
              on-resume = "brightnessctl -r";
            }
            {
              timeout = 150;
              on-timeout = "brightnessctl -s -d '*kbd_backlight*' set 0";
              on-resume = "brightnessctl -r -d '*kbd_backlight*'";
            }
            {
              timeout = 300;
              on-timeout = "loginctl lock-session";
            }
            {
              timeout = 480;
              on-timeout = "systemctl suspend";
            }
          ] else [
            # non-portable, just lock the screen after a while
            {
              timeout = 500;
              on-timeout = "loginctl lock-session";
            }
          ];
        };
      };
    }) users;
  };
}
