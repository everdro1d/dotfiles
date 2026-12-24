{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption mkDefault;

  cfg = config.dro1dSystems.profiles.hyprland;
in
{
  options.dro1dSystems.profiles.hyprland.enable = mkEnableOption "Enable the default hyprland profile (auto-start with UWSM).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      desktop.wm.hyprland = {
        enable = mkDefault true;
        uwsm = {
          enable = mkDefault true;
          autoStart = mkDefault true;
        };
      };

      desktop.setup = {
        enable = mkDefault true;
        pointerCursor = {
          enable = mkDefault true;
          package = mkDefault pkgs.vimix-cursors;
          name = mkDefault "Vimix-cursors";
          size = mkDefault 20;
        };
      };

      hardware = {
        bluetooth.tui.enable = mkDefault true;
      };

      applications = {
        anyrun.enable = mkDefault true;
        waybar.enable = mkDefault true;
        xplr = {
          enable = mkDefault true;
          isDefaultFileChooser = mkDefault true;
        };
        gazelle.enable = mkDefault true;
        notify-history-tui.enable = mkDefault true;
      };

      tools = {
        hyprlock.enable = mkDefault true;
        wlogout.enable = mkDefault true;
        hyprdynamicmonitors.enable = mkDefault true;
      };

      packages = {
        wiremix.enable = mkDefault true;
      };

      services = {
        hypridle.enable = mkDefault true;
        hyprpaper = {
          enable = mkDefault true;
          randomizer.enable = mkDefault true;
        };
        hyprsunset.enable = mkDefault true;

        mako.enable = mkDefault true;

        mounting.tui.enable = mkDefault true; # enabled in defaults profile
      };

      libraries.gtk = {
        enable = mkDefault true;

        theme = {
          package = mkDefault pkgs.kanagawa-gtk-theme;
          name = mkDefault "Kanagawa-B";
        };

        iconTheme = {
          package = mkDefault pkgs.kanagawa-icon-theme;
          name = mkDefault "oomox-Kanagawa";
        };

        enableXDGPortal = true;
      };

    };
  };
}
