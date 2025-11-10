{ ... }:
{
  programs.hyprlock = {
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
          path = "~/wallpapers/Girl056-H2.png";
          color = "rgb(31,31,40)"; # fallback
          blur_passes = 3;
          blur_size = 4;
          brightness = 0.45;
          vibrancy_darkness = 0.0;
        }
      ];

      label = [
        # Time
        {
          text = ''cmd[update:1000] echo "$(date +'%H:%M:%S')"'';

          font_size = 115;
          font_family = "JetBrains Mono Nerd Font";

          shadow_passes = 3;
          color = "rgba(221,216,187,0.8)";

          position = "0, -10%";
          halign = "center";
          valign = "top";
        }
        # Date
        {
          text = ''cmd[update:1000] echo "- $(date +'%A, %B %d') -" '';

          font_size = 18;
          font_family = "JetBrains Mono Nerd Font";

          shadow_passes = 3;
          color = "rgba(221,216,187,0.8)";

          position = "0, -27.5%";
          halign = "center";
          valign = "top";
        }
        # Username
        {
          text = "  $USER";

          font_size = 16;
          font_family = "JetBrains Mono Nerd Font";

          color = "rgba(221,216,187,0.8)";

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

          font_family = "JetBrains Mono Nerd Font";

          font_color = "rgb(221,216,187)";
          outer_color = "rgba(97,74,130,0.8) rgba(97,74,130,0.4) 45deg";
          inner_color = "rgba(31,31,40,0.8)";
          check_color = "rgba(204,109,0,0.8)";
          fail_color = "rgba(200,64,82,0.8)";

          placeholder_text = "Enter Password";
          fail_text = "Incorrect Password";

          outline_thickness = 5;
          shadow_passes = 2;

          position = "0, -20%";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };
}
