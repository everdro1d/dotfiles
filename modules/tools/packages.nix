{ config, lib, pkgs, ... }:
let
  inherit (lib) optional mkEnableOption;
  cfg = config.dro1dSystems.packages;
  con = config.dro1dSystems.desktop;
in
{
  options.dro1dSystems.packages = {
    htop.enable = mkEnableOption "Enable htop.";
    jq.enable = mkEnableOption "Enable jq.";
    wiremix.enable = mkEnableOption "Enable wiremix.";
    vlc.enable = mkEnableOption "Enable vlc.";
  };

  config = {
    environment.systemPackages = builtins.concatLists [
      (optional cfg.htop.enable pkgs.htop)
      (optional cfg.jq.enable pkgs.jq)
      (optional cfg.wiremix.enable pkgs.wiremix)
      (optional cfg.vlc.enable pkgs.vlc)

      (optional con.isWayland pkgs.wl-clipboard)
      (optional con.isXServer pkgs.xclip)
    ];
  };
}
