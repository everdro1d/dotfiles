{ config, lib, pkgs, ... }:
{
  programs = {
    firefox = {
      enable = true;
      preferences = {
        "widget.wayland.fractional-scale.enabled" = true;
        "layout.css.devPixelsPerPx" = "1.0";
      };
    };

    bash = {
      shellAliases = {
        rebuild-flake-desktop = "$NIX_DOTFILES/utils/rebuild-desktop.sh";
      };
    };
  };
}