{ inputs, pkgs, ... }:
{
  programs.notify-history = {
    enable = true;
    tui.package = inputs.notify-history-tui.packages.${pkgs.stdenv.hostPlatform.system}.notify-history;
    ctl.package = inputs.notify-history-tui.packages.${pkgs.stdenv.hostPlatform.system}.notify-history-ctl;

    daemon.enable = true;

    persistence = false;
    maxHistory = 0;
    bodyLines = 3;
    showApp = true;
    showHints = true;
    refreshTime = 5;
    escapeBody = false;

    colors = {
      foreground = "#ddd8bb";
      background = "#272a36";
      accent = "#7c91c6";
      highlight = "#363644";
      matching = "#ff9e3b";
    };
  };
}
