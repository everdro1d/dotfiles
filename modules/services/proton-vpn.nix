{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkOption mkEnableOption;
  cfg = config.dro1dSystems.services.proton-vpn;
in
{
  options.dro1dSystems.services.proton-vpn = mkOption {
    enable = mkEnableOption "Enable proton-vpn.";

    gui = {
      enable = mkEnableOption "Enable proton-vpn-cli.";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.proton-vpn-cli
    ]
    ++ lib.optional cfg.cli.enable pkgs.proton-vpn
    ;
  };
}
