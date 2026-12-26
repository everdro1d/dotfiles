{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption mkDefault;

  cfg = config.dro1dSystems.profiles.creative;
in
{
  options.dro1dSystems.profiles.creative.enable = mkEnableOption "Enable the creative profile (default applications etc).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      applications = {
        artcraft = {
          photocraft.enable = mkDefault true;
          filmcraft.enable = mkDefault true;
          soundcraft.enable = mkDefault true;
          figcraft.enable = mkDefault true;
        };
      };
    };
  };
}
