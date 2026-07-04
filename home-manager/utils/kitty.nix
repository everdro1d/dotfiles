{ config, ... }:
{
  programs.kitty = {
    enable = true;
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 12;
    };

    themeFile = if (config.nix-styles.isDark) then
      "kanagawa" else "kanagawa_light";

    settings = {
      cursor_blink_interval = 0;
      confirm_os_window_close = 0;
      background_opacity = "0.90";
      # background_opacity = if (config.nix-styles.isDark) then
      #   "0.85" else "0.90";
    };
  };
}
