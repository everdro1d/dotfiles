{ config, inputs, pkgs, ... }:
let
  pkg = inputs.notify-history-tui.packages.${pkgs.stdenv.hostPlatform.system};
  inherit (config.nix-styles) colors;
in
{
  programs.notify-history = {
    enable = true;
    tui.package = pkg.notify-history;
    ctl.package = pkg.notify-history-ctl;

    daemon.enable = true;

    persistence = false;
    maxHistory = 0;
    bodyLines = 3;
    showApp = true;
    showHints = true;
    refreshTime = 5;
    escapeBody = false;

    colors = {
      foreground = colors.hex.foreground;
      background = colors.hex.background;
      accent = colors.hex.color4;
      highlight = colors.hex.selection-background;
      matching = colors.hex.color16;
    };
  };
}
