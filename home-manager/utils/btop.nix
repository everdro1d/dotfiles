{ config, ... }:
{
  programs.btop = {
    enable = true;
    settings = {
      color_theme = config.nix-styles.activeTheme;
    };
  };
}
