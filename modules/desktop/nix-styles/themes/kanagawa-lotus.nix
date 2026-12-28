{ pkgs, ... }:
{
  nix-styles.themes.kanagawa-lotus = {
    gtk = {
      package = pkgs.kanagawa-gtk-theme;
      packageName = "Kanagawa-Light";
      iconPackage = pkgs.kanagawa-icon-theme;
      iconName = "oomox-Kanagawa";
    };

    kittyThemeFile = "kanagawa_light";

    colors = rec {
      # Sourced from: https://github.com/kovidgoyal/kitty-themes/blob/master/themes/kanagawa_light.conf

      #: The basic colors
      foreground           = "#545464";
      background           = "#f2ecbc";
      selection-foreground = "#43436c";
      selection-background = "#c9cbd1";

      #: URL underline color when overing with mouse
      url-color = "#73a7bc";

      #: Tab bar colors
      active-tab-foreground   = "#716e61";
      active-tab-background   = "#e5ddb0";
      inactive-tab-foreground = "#8a8980";
      inactive-tab-background = "#d5cea3";

      # custom
      waybar-active-workspace-foreground = color0;
      waybar-active-workspace-background = color13;

      #: Base 16 colors

      #: black
      color0 = "#1f1f28"; # dark background
      color8 = "#8a8980"; # comments

      #: red
      color1 = "#c84053"; # git delete
      color9 = "#d7474b"; # diagnostic error

      #: green
      color2 = "#6f894e"; # git add
      color10 = "#6e915f"; # strings

      #: yellow
      color3 = "#77713f"; # operators/regex
      color11 = "#836f4a"; # identifiers

      #: blue
      color4 = "#4d699b"; # functions/titles
      color12 = "#6693bf"; # special/builtins

      #: magenta
      color5 = "#b35b79"; # statements/keywords
      color13 = "#624c83"; # foreground light

      #: cyan
      color6 = "#597b75"; # diagnostic info
      color14 = "#5e857a"; # types

      #: white
      color7 = "#545464"; # foreground secondary
      color15 = "#43436c"; # foreground

      #: Extras
      color16 = "#cc6d00"; # const/imports/bool
      color17 = "#e82424"; # return/exceptions
    };
  };
}
