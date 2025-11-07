{ config, pkgs, ... }:
{
  programs = {
    kitty = {
      enable = true;
      font = {
        name = "JetBrainsMono Nerd Font";
        size = 12;
      };
      themeFile = "SpaceGray_Eighties";
    
      settings = {
        confirm_os_window_close = 0;
        background_opacity = "0.85";
      };
    };

    gazelle = {
      enable = true;

      settings = {
        theme = "tokyo-night";
      };
    };
  };

  xdg.configFile."hyprpaper".source = config.lib.file.mkOutOfStoreSymlink "./raw/hyprpaper.conf";

  xdg.configFile."uwsm/env".source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";

  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "./raw/nvim";
  xdg.configFile."nvim".recursive = true;
}
