{ pkgs, ... }:
{
  nix-styles.themes.rose-pine-moon = {
    gtk = {
      package = pkgs.rose-pine-gtk-theme;
      packageName = "rose-pine-moon";
      iconPackage = pkgs.rose-pine-gtk-theme;
      iconName = "oomox-rose-pine-moon";
    };

    kittyThemeFile = "rose-pine-moon";

    colors = rec {
      # Sourced from: https://github.com/kovidgoyal/kitty-themes/blob/master/themes/rose-pine-moon.conf

      #: The basic colors
      foreground           = "#e0def4";
      background           = "#232136";
      selection-foreground = "#e0def4";
      selection-background = "#44415a";

      #: URL underline color when overing with mouse
      url-color = "#c4a7e7";

      #: Tab bar colors
      active-tab-foreground   = "#e0def4";
      active-tab-background   = "#393552";
      inactive-tab-foreground = "#6e6a86";
      inactive-tab-background = "#232136";

      # custom
      waybar-active-workspace-foreground = foreground;
      waybar-active-workspace-background = url-color;

      #: Base 16 colors

      #: black
      color0  = "#393552";
      color8  = "#6e6a86";

      #: red
      color1  = "#eb6f92";
      color9  = "#eb6f92";

      #: green
      color2  = "#3e8fb0";
      color10 = "#3e8fb0";

      #: yellow
      color3  = "#f6c177";
      color11 = "#f6c177";

      #: blue
      color4  = "#9ccfd8";
      color12 = "#9ccfd8";

      #: magenta
      color5  = "#c4a7e7";
      color13 = "#c4a7e7";

      #: cyan
      color6  = "#ea9a97";
      color14 = "#ea9a97";

      #: white
      color7  = "#e0def4";
      color15 = "#e0def4";

      #: Extras (not included, using default)
      color16 = color1;
      color17 = color3;
    };
  };
}
