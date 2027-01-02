{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.dro1dSystems.applications.steam;
in
{
  options.dro1dSystems.applications.steam = {
    enable = mkEnableOption "Enable and setup Steam.";
  };

  config = mkIf cfg.enable {
    nixpkgs.config.allowUnfreePredicate =
      pkg:
      builtins.elem (lib.getName pkg) [
        "steam"
        "steam-original"
        "steam-unwrapped"
        "steam-run"
      ];

    hardware.steam-hardware.enable = true;

    programs.steam = {
      enable = true;
      # allow remoteplay through firewall
      remotePlay.openFirewall = true;
      # allow quick downloading of games over LAN
      localNetworkGameTransfers.openFirewall = true;
      # wayland steam input
      extest.enable = mkIf config.dro1dSystems.desktop.isWayland true;
    };
  };
}
