{ config, ... }:
let
  inherit (config.nix-styles) colors;
in
{
  programs.fzf = {
    enable = true;

    defaultOptions = [
      "--height=70%"
      "--layout=reverse"
      "--border"
      "--info inline"
    ];

    tmux = {
      enableShellIntegration = true;
    };

    fileWidgetOptions = [
      "--preview=\"test -f {} && bat {} || ls -lFaG --color=always {} | cut -d':' -f2 | cut -d' ' -f2\""
    ];

    changeDirWidgetOptions = [
      "--preview=\"test -d {} && ls -lFaG --color=always {} | cut -d':' -f2 | cut -d' ' -f2\" || bat {}"
    ];

    # requires restarting hyprland session to take effect.
    # - hyprland(uwsm) sources all vars on session launch
    #   and doesnt update them on rebuild. idk how to fix
    #   this yet.
    colors = {
      fg = colors.hex.foreground;
      bg = colors.hex.background;
      hl = colors.hex.color4;

      "fg+" = colors.hex.selection-foreground;
      "bg+" = colors.hex.selection-background;
      "hl+" = colors.hex.color12;

      info = colors.hex.color8;
      prompt = colors.hex.color16;
      pointer = colors.hex.color16;

      marker = colors.hex.color4;
      spinner = colors.hex.color16;
      header = colors.hex.color5;
    };
  };
}
