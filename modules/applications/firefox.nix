{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.dro1dSystems.applications.firefox;
in
{
  options.dro1dSystems.applications.firefox.enable = mkEnableOption "Enable and setup firefox";

  config = mkIf cfg.enable {
    programs.firefox = {
      enable = true;
      preferences = {
        "widget.wayland.fractional-scale.enabled" = mkIf config.dro1dSystems.desktop.isWayland true;
        "layout.css.devPixelsPerPx" = "1.0"; # fix scaling issues

        # Secure DNS with compat for Tailscale NS systems
        "network.trr.mode" = 3;
        "network.trr.uri" = "https://dns.quad9.net/dns-query";
        "network.trr.bootstrapAddr" = "9.9.9.9";
        "network.trr.excluded-domains" = "ts.net,axolotl-beardie.ts.net,server,home.arpa,lan";
      };
    };
  };
}
