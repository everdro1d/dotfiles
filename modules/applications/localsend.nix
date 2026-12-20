{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.dro1dSystems.applications.localsend;
in
{
  options.dro1dSystems.applications.localsend.enable = mkEnableOption "Enable and setup localsend";

  config = mkIf cfg.enable {
    programs.localsend = {
      enable = true;
      openFirewall = true;
    };
  };
}
