{ config, lib, ... }:
let
  inherit (lib) mkIf mkOption types;
  cfg = config.dro1dSystems.desktop;
in
{
  imports = [
    ./nix-styles
    ./wm

    ./fonts.nix
    ./loginManagers.nix
    ./setup.nix
  ];

  options.dro1dSystems.desktop = {
    isWayland = mkOption {
      type = types.bool;
      default = false;
      description = "Whether the current system's desktop is running under Wayland";
    };

    isXServer = mkOption {
      type = types.bool;
      default = false;
      description = "Whether the current system's desktop is running under XServer (X11)";
    };

    wallpapers = {
      allowAll = mkOption {
        type = types.bool;
        default = false;
        description = "Allow all wallpapers (light & dark)";
      };
    };
  };

  config = {
    environment.sessionVariables.NIXOS_OZONE_WL = mkIf cfg.isWayland "1";
  };
}
