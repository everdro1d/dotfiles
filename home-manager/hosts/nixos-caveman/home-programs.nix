{ config, ... }:
{
  programs = {

    kitty = {
      enable = true;
      font = {
        name = "JetBrainsMono Nerd Font";
        size = 12;
      };

      themeFile = if (config.nix-styles.activeTheme == "dark") then
                    "kanagawa" else "kanagawa_light";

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

  xdg = {
    configFile."uwsm/env".source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
  };
}
