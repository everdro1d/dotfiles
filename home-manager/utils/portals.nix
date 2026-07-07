{ ... }:
{
  # see apps/xplr-picker for xplr termfilechooser impl
  xdg.portal = {
    enable = true;

    config.common = {
      # set gtk portal as fallback for all not covered by chosen wm
      default = [ "gtk" ];
    };
  };
}
