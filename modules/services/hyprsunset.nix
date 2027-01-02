{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkEnableOption
    mkOption
    types
    mapAttrs
    ;

  cfg = config.dro1dSystems.services.hyprsunset;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.services.hyprsunset = {
    enable = mkEnableOption "Enable and setup hyprsunset.";

    profile = mkOption {
      type = with types; listOf attrs;
      default = [
        {
          time = "06:00";
          temperature = 6000;
        }
        {
          time = "18:00";
          temperature = 3000;
        }
      ];
      description = "Time based rules to change display color temperature.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = config.dro1dSystems.desktop.wm.hyprland.enable;
        message = "Error: cant enable ${cfg} - hyprland is not enabled.";
      }
    ];

    environment.systemPackages = [
      pkgs.hyprsunset
    ];

    home-manager = {
      users = mapAttrs (_username: _u: {
        services.hyprsunset = {
          enable = true;
          settings = {
            max-gamma = 100;
            profile = cfg.profile;
          };

          systemdTarget = "graphical-session.target";
        };
      }) users;
    };
  };
}
