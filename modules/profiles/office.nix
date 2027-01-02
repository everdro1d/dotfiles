{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption mkDefault;

  defTrue = mkDefault true;

  cfg = config.dro1dSystems.profiles.office;
in
{
  options.dro1dSystems.profiles.office.enable =
    mkEnableOption "Enable the office profile (default applications etc).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      applications = {
        artcraft = {
          wordcraft.enable = defTrue;
          gridcraft.enable = defTrue;
          deckcraft.enable = defTrue;
        };
      };
    };
  };
}
