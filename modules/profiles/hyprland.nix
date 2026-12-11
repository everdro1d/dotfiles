{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.dro1dSystems.profiles.hyprland;
in
{
  options.dro1dSystems.profiles.hyprland.enable = mkEnableOption "Enable the default hyprland profile (auto-start with UWSM).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      desktop.wm.hyprland = {
        enable = true;
        uwsm = {
          enable = true;
          autoStart = true;
        };
      };

      desktop.setup = {
        enable = true;
        pointerCursor = {
          enable = true;
          package = pkgs.vimix-cursors;
          name = "Vimix-cursors";
          size = 20;
        };
      };

      hardware = {
        bluetooth.tui.enable = true;
      };

      applications = {
        anyrun.enable = true;
        waybar.enable = true;
        xplr = {
          enable = true;
          isDefaultFileChooser = true;
        };
        gazelle.enable = true;
        notify-history-tui.enable = true;
      };

      tools = {
        hyprlock.enable = true;
        wlogout.enable = true;
        hyprdynamicmonitors.enable = true;
      };

      packages = {
        wiremix.enable = true;
      };

      services = {
        hypridle.enable = true;
        hyprpaper = {
          enable = true;
          randomizer.enable = true;
        };
        hyprsunset.enable = true;

        mako.enable = true;

        mounting.tui.enable = true; # enabled in defaults profile
      };

      libraries.gtk = {
        enable = true;

        theme = {
          package = pkgs.kanagawa-gtk-theme;
          name = "Kanagawa-B";
        };

        iconTheme = {
          package = pkgs.kanagawa-icon-theme;
          name = "oomox-Kanagawa";
        };

        enableXDGPortal = true;
      };

    };
  };
}
