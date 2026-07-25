{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkOption mkEnableOption;
  cfg = config.dro1dSystems.services.synology-drive;
in
{
  options.dro1dSystems.services.synology-drive = mkOption {
    enable = mkEnableOption "Enable synology-drive.";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      synology-drive-client
    ];
  };
}
