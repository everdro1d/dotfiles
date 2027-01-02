{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption mkDefault;

  defTrue = mkDefault true;

  cfg = config.dro1dSystems.profiles.hyprland;
in
{
  options.dro1dSystems.profiles.hyprland.enable =
    mkEnableOption "Enable the default hyprland profile (auto-start with UWSM).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      desktop.wm.hyprland = {
        enable = defTrue;
        uwsm = {
          enable = defTrue;
          autoStart = defTrue;
        };
      };

      desktop.setup = {
        enable = defTrue;
        pointerCursor = {
          enable = defTrue;
          package = mkDefault pkgs.vimix-cursors;
          name = mkDefault "Vimix-cursors";
          size = mkDefault 20;
        };
      };

      hardware = {
        bluetooth.tui.enable = defTrue;
      };

      applications = {
        anyrun.enable = defTrue;
        waybar.enable = defTrue;
        xplr = {
          enable = defTrue;
          isDefaultFileChooser = defTrue;
        };
        gazelle.enable = defTrue;
        notify-history-tui.enable = defTrue;
      };

      tools = {
        hyprlock.enable = defTrue;
        wlogout.enable = defTrue;
        hyprdynamicmonitors.enable = defTrue;
      };

      packages = {
        wiremix.enable = defTrue;
      };

      services = {
        hypridle.enable = defTrue;
        hyprpaper = {
          enable = defTrue;
          randomizer.enable = defTrue;
        };
        hyprsunset.enable = defTrue;

        mako.enable = defTrue;

        mounting.tui.enable = defTrue; # enabled in defaults profile
      };

      libraries.gtk = {
        enable = defTrue;

        theme = {
          package = mkDefault config.nix-styles.themes.${config.nix-styles.activeTheme}.gtk.package;
          name = mkDefault config.nix-styles.themes.${config.nix-styles.activeTheme}.gtk.packageName;
        };

        iconTheme = {
          package = mkDefault config.nix-styles.themes.${config.nix-styles.activeTheme}.gtk.iconPackage;
          name = mkDefault config.nix-styles.themes.${config.nix-styles.activeTheme}.gtk.iconName;
        };

        enableXDGPortal = true;
      };

    };
  };
}
