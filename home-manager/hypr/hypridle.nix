{ hostName, ... }:
{
  services.hypridle = {
    enable = true;

    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch dpms on";
      };

      listener = if (hostName == "nixos-caveman") then [
        {
          timeout = 150;
          on-timeout = "brightnessctl -s set 10";
          on-resume = "brightnessctl -r";
        }
        {
          timeout = 150;
          on-timeout = "brightnessctl -s -d '*kbd_backlight*' set 0";
          on-resume = "brightnessctl -r -d '*kbd_backlight*'";
        }
        {
          timeout = 300;
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = 480;
          on-timeout = "systemctl suspend";
        }
      ] else [
        # non-portable, just lock the screen after a while
        {
          timeout = 500;
          on-timeout = "loginctl lock-session";
        }
      ];
    };
  };
}

