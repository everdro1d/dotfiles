{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.dro1dSystems.hardware.bluetooth;
in
{
  options.dro1dSystems.hardware.bluetooth = {
    enable = mkEnableOption "Enable and setup bluetooth";

    tui = {
      enable = mkEnableOption "Enable bluetui - bluetooth mgmt tui";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [ ]
    ++ lib.optional cfg.tui.enable pkgs.bluetui
    ;

    hardware = {
      bluetooth = {
        enable = true;
        powerOnBoot = true;
      };
    };
  };
}
