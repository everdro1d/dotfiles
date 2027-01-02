{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.tools.hyprdynamicmonitors;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.tools.hyprdynamicmonitors = {
    enable = mkEnableOption "Enable and setup hyprdynamicmonitors.";
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = config.dro1dSystems.desktop.wm.hyprland.enable;
        message = "Error: cant enable ${cfg} - hyprland is not enabled.";
      }
    ];

    environment.systemPackages = [
      inputs.hyprdynamicmonitors.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    home-manager = {
      sharedModules = [
        inputs.hyprdynamicmonitors.homeManagerModules.default
      ];

      users = mapAttrs (_username: _u: {
        home.hyprdynamicmonitors = {
          enable = true;

          # Or use a configuration file
          configFile = ./monitors/config.toml;

          extraFiles = {
            "hyprdynamicmonitors/hyprconfigs" = ./monitors/hyprconfigs;
          };

          systemdTarget = "graphical-session.target";

          extraFlags = [ "--debug" ];

          serviceOptions = {
            # Add custom systemd service options here
          };
        };
      }) users;
    };
  };
}
