{ pkgs, ... }:
{
  nix-styles.themes.kanagawa-wave = {
    gtk = {
      package = pkgs.kanagawa-gtk-theme;
      packageName = "Kanagawa-Dark";
      iconPackage = pkgs.kanagawa-icon-theme;
      iconName = "oomox-Kanagawa";
    };

    kittyThemeFile = "kanagawa";

    colors = rec {
      # Sourced from: https://github.com/kovidgoyal/kitty-themes/blob/master/themes/kanagawa.conf

      #: The basic colors
      foreground           = "#dcd7ba"; # fujiWhite
      background           = "#1f1f28"; # sumiInk1
      selection-foreground = "#c8c093"; # oldWhite
      selection-background = "#2d4f67"; # waveBlue2

      #: URL underline color when overing with mouse
      url-color = "#72a7bc";

      #: Tab bar colors
      active-tab-foreground   = "#c8c093"; # oldWhite
      active-tab-background   = "#1f1f28"; # sumiInk1
      inactive-tab-foreground = "#727169"; # fujiGray
      inactive-tab-background = "#1f1f28"; # sumiInk1

      # custom
      waybar-active-workspace-foreground = color0;
      waybar-active-workspace-background = color13;

      #: Base 16 colors

      #: black
      color0  = "#16161d"; # dark background - sumiInk0
      color8  = "#727169"; # comments - fujiGray

      #: red
      color1  = "#c34043"; # git delete - autumnRed
      color9  = "#e82424"; # diagnostic error - samuraiRed

      #: green
      color2  = "#76946a"; # git add - autumnGreen
      color10 = "#98bb6c"; # strings - springGreen

      #: yellow
      color3  = "#c0a36e"; # operators/regex - boatYellow2
      color11 = "#e6c384"; # identifiers - carpYellow

      #: blue
      color4  = "#7e9cd8"; # functions/titles - crystalBlue
      color12 = "#7fb4ca"; # special/builtins - springBlue

      #: magenta
      color5  = "#957fb8"; # statements/keywords - oniViolet
      color13 = "#938aa9"; # foreground light - springViolet1

      #: cyan
      color6  = "#6a9589"; # diagnostic info - waveAqua1
      color14 = "#7aa89f"; # types - waveAqua2

      #: white
      color7  = "#c8c093"; # foreground secondary - oldWhite
      color15 = "#dcd7ba"; # foreground - #fujiWhite

      #: Extras
      color16 = "#ffa066"; # const/imports/bool - surimiOrange
      color17 = "#ff5d62"; # return/exceptions - peachRed
    };
  };
}
