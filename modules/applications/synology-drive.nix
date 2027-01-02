{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption;
  cfg = config.dro1dSystems.applications.synology-drive;
in
{
  options.dro1dSystems.applications.synology-drive.enable = mkEnableOption "Enable synology-drive.";

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      synology-drive-client
    ];
  };
}
