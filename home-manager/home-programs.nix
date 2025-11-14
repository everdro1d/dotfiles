{ config, pkgs, ... }:
{
  programs = {

    kitty = {
      enable = true;
      font = {
        name = "JetBrainsMono Nerd Font";
        size = 12;
      };

      themeFile = "kanagawabones";

      settings = {
        confirm_os_window_close = 0;
        background_opacity = "0.85";
      };
    };

    gazelle = {
      enable = true;

      settings = {
        theme = "catppuccin-mocha";
      };
    };
  };

  # define custom pkgs
  home.packages = with pkgs; [
    (writeShellScriptBin "run-tplay" (builtins.readFile ./raw/utils/tplay-special.sh))
  ];
  xdg = {
    configFile."uwsm/env".source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
  };
}
