{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkOption mkEnableOption;

  cfg = config.dro1dSystems.profiles.games;
in
{
  options.dro1dSystems.profiles.games = mkOption {
    enable = mkEnableOption "Enable the games profile (default applications/launchers etc).";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      prismlauncher # mc launcher
    ];

    dro1dSystems = {
      applications = {
        steam.enable = true;
      };
    };
  };
}
