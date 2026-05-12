{ ... }:
{
  nix-styles.themes.kanagawa-wave = {
    colors = {
      # Sourced from: https://github.com/kovidgoyal/kitty-themes/blob/master/themes/kanagawa.conf

      #: The basic colors
      foreground           = "#dcd7ba";
      background           = "#1f1f28";
      selection-foreground = "#c8c093";
      selection-background = "#2d4f67";

      #: URL underline color when overing with mouse
      url-color = "#72a7bc";

      #: Tab bar colors
      active-tab-foreground   = "#c8c093";
      active-tab-background   = "#1f1f28";
      inactive-tab-foreground = "#727169";
      inactive-tab-background = "#1f1f28";

      #: Base 16 colors

      #: black
      color0 = "#16161d"; # dark background
      color8 = "#727169"; # comments

      #: red
      color1 = "#c34043"; # git delete
      color9 = "#e82424"; # diagnostic error

      #: green
      color2 = "#76946a"; # git add
      color10 = "#98bb6c"; # strings

      #: yellow
      color3 = "#c0a36e"; # operators/regex
      color11 = "#e6c384"; # identifiers

      #: blue
      color4 = "#7e9cd8"; # functions/titles
      color12 = "#7fb4ca"; # special/builtins

      #: magenta
      color5 = "#957fb8"; # statements/keywords
      color13 = "#938aa9"; # foreground light

      #: cyan
      color6 = "#6a9589"; # diagnostic info
      color14 = "#7aa89f"; # types

      #: white
      color7 = "#c8c093"; # foreground secondary
      color15 = "#dcd7ba"; # foreground

      #: Extras
      color16 = "#ffa066"; # const/imports/bool
      color17 = "#ff5d62"; # return/exceptions
    };
  };
}
