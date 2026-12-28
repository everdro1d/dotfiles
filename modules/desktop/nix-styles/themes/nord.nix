{ pkgs, ... }:
{
  nix-styles.themes.nord = {
    gtk = {
      package = pkgs.nordic;
      packageName = "Nordic";
      iconPackage = pkgs.zafiro-icons;
      iconName = "Zafiro-icons";
    };

    kittyThemeFile = "Nord";

    colors = rec {
      # Sourced from: https://github.com/kovidgoyal/kitty-themes/blob/master/themes/Nord.conf

      #: The basic colors
      foreground           = "#d8dee9";
      background           = "#2e3440";
      selection-foreground = "#d8dee9";
      selection-background = "#434c5e";

      #: URL underline color when overing with mouse
      url-color = "#0087bd";

      #: Tab bar colors
      active-tab-foreground   = "#3b4252";
      active-tab-background   = "#88c0d0";
      inactive-tab-foreground = "#e5e9f0";
      inactive-tab-background = "#4c566a";

      # custom
      waybar-active-workspace-foreground = active-tab-foreground;
      waybar-active-workspace-background = active-tab-background;

      #: Base 16 colors

      #: black
      color0  = "#3b4252";
      color8  = "#4c566a";

      #: red
      color1  = "#bf616a";
      color9  = "#bf616a";

      #: green
      color2  = "#a3be8c";
      color10 = "#a3be8c";

      #: yellow
      color3  = "#ebcb8b";
      color11 = "#d08770";

      #: blue
      color4  = "#81a1c1";
      color12 = "#5e81ac";

      #: magenta
      color5  = "#b48ead";
      color13 = "#b48ead";

      #: cyan
      color6  = "#88c0d0";
      color14 = "#8fbcbb";

      #: white
      color7  = "#e5e9f0";
      color15 = "#eceff4";

      #: Extras (not included, using default)
      color16 = color1;
      color17 = color3;
    };
  };
}
