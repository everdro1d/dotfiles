{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkOption mkEnableOption;

  cfg = config.dro1dSystems.profiles.monitoring;
in
{
  options.dro1dSystems.profiles.monitoring = mkOption {
    enable = mkEnableOption "Enable the monitoring profile (default monitoring tools etc).";
  };

  config = mkIf cfg.enable {
    dro1dSystems = {
      tools = {
        bandwhich.enable = true;
        btop.enable = true;
      };

      packages = {
        htop.enable = true;
      };
    };
  };
}
