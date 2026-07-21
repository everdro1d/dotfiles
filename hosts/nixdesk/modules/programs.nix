{ pkgs, ... }:
{
  programs = {
    firefox = {
      enable = true;
      preferences = {
        "widget.wayland.fractional-scale.enabled" = true;
        "layout.css.devPixelsPerPx" = "1.0";
      };
    };

    steam = {
      enable = true;
      remotePlay.openFirewall = true; # allow remoteplay through firewall
      localNetworkGameTransfers.openFirewall = true; # allow quick downloading of games over LAN
      extest.enable = true; # wayland steam input
    };
  };
}
