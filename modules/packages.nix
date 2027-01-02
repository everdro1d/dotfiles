{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf optional mkEnableOption;
  cfg = config.dro1dSystems.packages;
  con = config.dro1dSystems.desktop;
in
{
  options.dro1dSystems.packages = {
    # tools
    htop.enable = mkEnableOption "Enable htop.";
    jq.enable = mkEnableOption "Enable jq.";
    just.enable = mkEnableOption "Enable just (justfile).";

    # applications
    wiremix.enable = mkEnableOption "Enable wiremix.";
    vlc.enable = mkEnableOption "Enable vlc.";
  };

  config = {
    environment = {
      systemPackages = builtins.concatLists [
        # tools
        (optional cfg.htop.enable pkgs.htop)
        (optional cfg.jq.enable pkgs.jq)
        (optional cfg.just.enable pkgs.just)

        # applications
        (optional cfg.wiremix.enable pkgs.wiremix)
        (optional cfg.vlc.enable pkgs.vlc)

        # desktop specific clipboards
        (optional con.isWayland pkgs.wl-clipboard)
        (optional con.isXServer pkgs.xclip)
      ];

      # add some shell aliases (consider scope drift when adding)
      shellAliases = {
        j = mkIf cfg.just.enable "just";
      };
    };
  };
}
