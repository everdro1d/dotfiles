{ pkgs, ... }:
{
  nix-styles.themes.rose-pine = {
    gtk = {
      package = pkgs.rose-pine-gtk-theme;
      packageName = "rose-pine";
      iconPackage = pkgs.rose-pine-gtk-theme;
      iconName = "oomox-rose-pine";
    };

    kittyThemeFile = "rose-pine";

    colors = rec {
      # Sourced from: https://github.com/kovidgoyal/kitty-themes/blob/master/themes/rose-pine.conf

      #: The basic colors
      foreground           = "#e0def4";
      background           = "#191724";
      selection-foreground = "#e0def4";
      selection-background = "#403d52";

      #: URL underline color when overing with mouse
      url-color = "#c4a7e7";

      #: Tab bar colors
      active-tab-foreground   = "#e0def4";
      active-tab-background   = "#26233a";
      inactive-tab-foreground = "#6e6a86";
      inactive-tab-background = "#191724";

      # custom
      waybar-active-workspace-foreground = color0;
      waybar-active-workspace-background = url-color;

      #: Base 16 colors

      #: black
      color0  = "#26233a";
      color8  = "#6e6a86";

      #: red
      color1  = "#eb6f92";
      color9  = "#eb6f92";

      #: green
      color2  = "#31748f";
      color10 = "#31748f";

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
      color6  = "#ebbcba";
      color14 = "#ebbcba";

      #: white
      color7  = "#e0def4";
      color15 = "#e0def4";

      #: Extras (not included, using default)
      color16 = color1;
      color17 = color3;
    };
  };
}
