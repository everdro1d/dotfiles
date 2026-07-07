{ ... }:
{
  # see apps/xplr-picker for xplr termfilechooser impl
  xdg.portal = {
    enable = true;

    config.common = {
      default = [ "hyprland" "gtk" ];
    };
  };
}
