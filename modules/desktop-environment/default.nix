{ lib, ... }:
{
  imports = [
    ./wm

    ./setup.nix
  ];

  options.dro1dSystems.desktop = let
    inherit (lib) mkOption types;
  in {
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

    wallpapers = {};
  };
}
