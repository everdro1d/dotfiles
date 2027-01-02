{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  pkg = inputs.notify-history-tui.packages.${pkgs.stdenv.hostPlatform.system};
  inherit (config.nix-styles) colors;
  inherit (lib) mkIf mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.applications.notify-history-tui;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.applications.notify-history-tui.enable =
    mkEnableOption "Enable and setup notify-history-tui";

  config = mkIf cfg.enable {

    home-manager = {
      sharedModules = [
        inputs.notify-history-tui.homeManagerModules.default
      ];

      users = mapAttrs (_username: _u: {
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
      }) users;
    };
  };
}
