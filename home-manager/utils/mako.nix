{ config, ... }:
let
  inherit (config.nix-styles) colors;
in
{
  services.mako = {
    enable = true;
    settings = {
      "actionable=true" = {
        anchor = "bottom-right";
      };
      actions = true;
      anchor = "top-right";
      layer = "top";

      background-color = colors.hex.background;
      text-color = colors.hex.foreground;

      border-color = colors.hex.color5;
      border-radius = 2;

      progress-color = colors.hex.color1;

      default-timeout = 6500;
      ignore-timeout = false;

      history = false;
      # max-history = 1000;

      icons = false; # broken, icons in kanagawa theme dont match XDG icon spec
      # icon-path = "";
      markup = true;

      margin = 10;

      width = 250;
      height = 100;
    };
  };
}
