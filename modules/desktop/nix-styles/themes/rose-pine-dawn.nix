{ pkgs, ... }:
{
  nix-styles.themes.rose-pine-dawn = {
    gtk = {
      package = pkgs.rose-pine-gtk-theme;
      packageName = "rose-pine-dawn";
      iconPackage = pkgs.rose-pine-gtk-theme;
      iconName = "oomox-rose-pine-dawn";
    };

    kittyThemeFile = "rose-pine-dawn";

    colors = rec {
      # Sourced from: https://github.com/kovidgoyal/kitty-themes/blob/master/themes/rose-pine-dawn.conf

      #: The basic colors
      foreground           = "#575279";
      background           = "#faf4ed";
      selection-foreground = "#575279";
      selection-background = "#dfdad9";

      #: URL underline color when overing with mouse
      url-color = "#907aa9";

      #: Tab bar colors
      active-tab-foreground   = "#575279";
      active-tab-background   = "#f2e9e1";
      inactive-tab-foreground = "#9893a5";
      inactive-tab-background = "#faf4ed";

      # custom
      waybar-active-workspace-foreground = foreground;
      waybar-active-workspace-background = url-color;

      #: Base 16 colors

      #: black
      color0  = "#f2e9e1";
      color8  = "#9893a5";

      #: red
      color1  = "#b4637a";
      color9  = "#b4637a";

      #: green
      color2  = "#286983";
      color10 = "#286983";

      #: yellow
      color3  = "#ea9d34";
      color11 = "#ea9d34";

      #: blue
      color4  = "#56949f";
      color12 = "#56949f";

      #: magenta
      color5  = "#907aa9";
      color13 = "#907aa9";

      #: cyan
      color6  = "#d7827e";
      color14 = "#d7827e";

      #: white
      color7  = "#575279";
      color15 = "#575279";

      #: Extras (not included, using default)
      color16 = color1;
      color17 = color3;
    };
  };
}
