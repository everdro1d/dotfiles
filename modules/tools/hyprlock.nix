{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;
  inherit (config.dro1dSystems.desktop) fonts;

  cfg = config.dro1dSystems.tools.hyprlock;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.tools.hyprlock = {
    enable = mkEnableOption "Enable and setup hyprlock.";
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = config.dro1dSystems.desktop.wm.hyprland.enable;
        message = "Error: cant enable ${cfg} - hyprland is not enabled.";
      }
    ];

    environment.systemPackages = [
      pkgs.hyprlock
    ];

    home-manager = {
      users = mapAttrs (_username: _u: {
        programs.hyprlock =
          let
            inherit (config.nix-styles) colors;
            shadow_passes = if config.nix-styles.isDark then 3 else 0;
            shadow_color = colors.rgb.foreground; # if config.nix-styles.isDark then colors.rgb.foreground else colors.rgb.background;
          in
          {
            enable = true;
            settings = {
              general = {
                hide_cursor = true;
                ignore_empty_input = true;
              };

              animations = {
                enabled = true;
                fade_in = {
                  duration = 300;
                  bezier = "easeOutQuint";
                };
                fade_out = {
                  duration = 300;
                  bezier = "easeOutQuint";
                };
                inputFieldDots = {
                  duration = 20;
                  bezier = "Linear";
                };
              };

              background = [
                {
                  path = "screenshot";
                  color = colors.rgb.background; # fallback
                  blur_passes = 3;
                  blur_size = 4;
                  brightness = 0.75;
                  vibrancy_darkness = 0.0;
                }
              ];

              label = [
                # Time
                {
                  text = ''cmd[update:1000] echo "$(date +'%H:%M:%S')"'';

                  font_size = 115;
                  font_family = fonts.default.name;

                  shadow_passes = shadow_passes;
                  shadow_color = shadow_color;

                  color = "rgba(${colors.inner.rgb.foreground},0.8)";

                  position = "0, -10%";
                  halign = "center";
                  valign = "top";
                }
                # Date
                {
                  text = ''cmd[update:1000] echo "- $(date +'%A, %B %d') -" '';

                  font_size = 18;
                  font_family = fonts.default.name;

                  shadow_passes = shadow_passes;
                  shadow_color = shadow_color;

                  color = "rgba(${colors.inner.rgb.foreground},0.8)";

                  position = "0, -27.5%";
                  halign = "center";
                  valign = "top";
                }
                # Username
                {
                  text = "  $USER";

                  font_size = 16;
                  font_family = fonts.default.name;

                  color = "rgba(${colors.inner.rgb.foreground},0.8)";

                  position = "0, -12.5%";
                  halign = "center";
                  valign = "center";
                }
              ];

              input-field = [
                {
                  size = "20%, 5%";
                  monitor = "";

                  dots_center = true;
                  dots_spacing = 0.4;

                  hide_input = false;
                  fade_on_empty = false;

                  font_family = fonts.default.name;

                  font_color = colors.rgb.foreground;
                  outer_color = "rgba(${colors.inner.rgb.color5},0.8) rgba(${colors.inner.rgb.color5},0.4) 45deg";
                  inner_color = "rgba(${colors.inner.rgb.background},0.8)";
                  check_color = "rgba(${colors.inner.rgb.color16},0.8)";
                  fail_color = "rgba(${colors.inner.rgb.color1},0.8)";

                  placeholder_text = "Enter Password";
                  fail_text = "Incorrect Password";

                  outline_thickness = 5;

                  position = "0, -20%";
                  halign = "center";
                  valign = "center";
                }
              ];
            };
          };
      }) users;
    };
  };
}
