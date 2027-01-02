{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption mkDefault;

  defTrue = mkDefault true;

  cfg = config.dro1dSystems.profiles.monitoring;
in
{
  options.dro1dSystems.profiles.monitoring.enable =
    mkEnableOption "Enable the monitoring profile (default monitoring tools etc).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      tools = {
        bandwhich.enable = defTrue;
        btop.enable = defTrue;
      };

      packages = {
        htop.enable = defTrue;
      };
    };
  };
}
