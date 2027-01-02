{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption mkDefault;

  defTrue = mkDefault true;

  cfg = config.dro1dSystems.profiles.creative;
in
{
  options.dro1dSystems.profiles.creative.enable =
    mkEnableOption "Enable the creative profile (default applications etc).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      applications = {
        artcraft = {
          photocraft.enable = defTrue;
          filmcraft.enable = defTrue;
          soundcraft.enable = defTrue;
          figcraft.enable = defTrue;
        };
      };
    };
  };
}
