{ pkgs, ... }:
{
  nix-styles.themes.kanagawa-dragon = {
    gtk = {
      package = pkgs.kanagawa-gtk-theme;
      packageName = "Kanagawa-Dark-Dragon";
      iconPackage = pkgs.kanagawa-icon-theme;
      iconName = "oomox-Kanagawa";
    };

    kittyThemeFile = "kanagawa_dragon";

    colors = rec {
      # Sourced from: https://github.com/kovidgoyal/kitty-themes/blob/master/themes/kanagawa_dragon.conf

      #: The basic colors
      foreground           = "#c5c9c5";
      background           = "#181616";
      selection-foreground = "#c8c093";
      selection-background = "#2d4f67";

      #: URL underline color when overing with mouse
      url-color = "#72a7bc";

      #: Tab bar colors
      active-tab-foreground   = "#c8c093";
      active-tab-background   = "#12120f";
      inactive-tab-foreground = "#a6a69c";
      inactive-tab-background = "#12120f";

      # custom
      waybar-active-workspace-foreground = color0;
      waybar-active-workspace-background = color13;

      #: Base 16 colors

      #: black
      color0  = "#0d0c0c"; # dark background
      color8  = "#a6a69c"; # comments

      #: red
      color1  = "#c4746e"; # git delete
      color9  = "#e46876"; # diagnostic error

      #: green
      color2  = "#8a9a7b"; # git add
      color10 = "#87a987"; # strings

      #: yellow
      color3  = "#c4b28a"; # operators/regex
      color11 = "#e6c384"; # identifiers

      #: blue
      color4  = "#8ba4b0"; # functions/titles
      color12 = "#7fb4ca"; # special/builtins

      #: magenta
      color5  = "#a292a3"; # statements/keywords
      color13 = "#938aa9"; # foreground light

      #: cyan
      color6  = "#8ea4a2"; # diagnostic info
      color14 = "#7aa89f"; # types

      #: white
      color7  = "#c8c093"; # foreground secondary
      color15 = "#c5c9c5"; # foreground

      #: Extras
      color16 = "#b6927b"; # const/imports/bool
      color17 = "#b98d7b"; # return/exceptions
    };
  };
}
