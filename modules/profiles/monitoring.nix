{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption mkDefault;

  cfg = config.dro1dSystems.profiles.monitoring;
in
{
  options.dro1dSystems.profiles.monitoring.enable = mkEnableOption "Enable the monitoring profile (default monitoring tools etc).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      tools = {
        bandwhich.enable = mkDefault true;
        btop.enable = mkDefault true;
      };

      packages = {
        htop.enable = mkDefault true;
      };
    };
  };
}
