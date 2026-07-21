{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.services.hyprsunset;
  users = config.dro1dSystems.users.users;
in
{
  options.dro1dSystems.services.hyprsunset = {
    enable = mkEnableOption "Enable and setup hyprsunset.";
  };

  config = mkIf cfg.enable {
    assertions = [{
      assertion = config.dro1dSystems.desktop.wm.hyprland.enable;
      message = "Error: cant enable ${cfg} - hyprland is not enabled.";
    }];

    environment.systemPackages = [
      pkgs.hyprsunset
    ];

    home-manager = {
      users = mapAttrs (username: u: {
        services.hyprsunset = {
          enable = true;
          settings = {
            max-gamma = 100;

            profile = [
              {
                time = "06:00";
                temperature = 6000;
              }
              {
                time = "20:00";
                temperature = 3000;
              }
            ];
          };

          systemdTarget = "graphical-session.target";
        };
      }) users;
    };
  };
}
