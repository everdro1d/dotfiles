{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkEnableOption
    mkOption
    types
    ;
  cfg = config.dro1dSystems.services.proton-vpn;
in
{
  options.dro1dSystems.services.proton-vpn = {
    enable = mkEnableOption "Enable proton-vpn.";

    gui = {
      enable = mkEnableOption "Enable proton-vpn-cli.";
      autoStart = mkOption {
        type = types.bool;
        default = false;
        description = "Open proton vpn on startup.";
      };
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.proton-vpn-cli
    ]
    ++ lib.optional cfg.gui.enable pkgs.proton-vpn;
  };
}
