{ self, config, pkgs, ... }:

# https://www.nerdfonts.com/cheat-sheet
# symbol lookup
let
  inherit (config.nix-styles) colors;
in
{
  programs.waybar = {
    enable = true;
    style = let
      module-bg = if (config.nix-styles.isDark) then colors.inner.rgb.color0 else colors.inner.rgb.active-tab-background;
    in ''
      @define-color bar-background rgba(${colors.inner.rgb.background},0.8); /* bar background - bak:rgba(43, 46, 55, 0.6) */
      @define-color module-background rgba(${module-bg},0.8); /* module background - bak:rgba(59,62,71,0.8) */

      @define-color active-workspace-background ${colors.hex.color13}; /* active workspace background */
      @define-color inactive-workspace-background ${colors.hex.inactive-tab-background}; /* inactive workspace background */

      @define-color foreground ${colors.hex.foreground}; /* foreground - bak:b8b8b8*/
      @define-color active-workspace-foreground ${colors.hex.active-tab-background}; /* foreground - bak:b8b8b8*/
      @define-color foreground-dull rgba(${colors.inner.rgb.foreground},0.4); /* foreground secondary */

      @define-color urgent-red-workspace-background ${colors.hex.color1}; /* urgent red */
      @define-color bluetooth-blue-active ${colors.hex.color12}; /* bluetooth blue */
      @define-color warning-orange-foreground ${colors.hex.color16}; /* warning orange - bak:a16946 */
      @define-color charging-green-foreground ${colors.hex.color2};

      ${builtins.readFile (self + /home-manager/raw/apps/waybar-style.css)}
    '';

    settings = [{
      layer = "top";
      position = "top";
      mode = "dock";
      exclusive = true;
      passthrough = false;

      modules-left = [
        "ext/workspaces"
        "custom/divider"
        "idle_inhibitor"
        "pulseaudio"
        "group/group-left"
        "mpris"
        "custom/divider"
      ];

      modules-center = [
        "hyprland/window"
      ];

      modules-right = [
        "custom/divider"
        "tray"
        "battery"
        "group/group-right"
        "custom/divider"
        "clock"
        "custom/divider"
        "custom/powermenu"
      ];

      # GROUPS ---------------
      "group/group-left" = {
        orientation = "horizontal";
        drawer = {
          transition-duration = 500;
          children-class = "group-left";
          transition-left-to-right = true;
          click-to-reveal = true;
          start-expanded = true;
        };
        modules = [
          "custom/right-arrow"
          "custom/theme-switch"
          "custom/hyprpaper-randomizer-cycle"
          "keyboard-state"
          "backlight"
        ];
      };

      "group/group-right" = {
        orientation = "horizontal";
        drawer = {
          transition-duration = 500;
          children-class = "group-right";
          transition-left-to-right = false;
          click-to-reveal = true;
          start-expanded = true;
        };
        modules = [
          "custom/left-arrow"
          "network"
          "bluetooth"
          "custom/notifications"
          # "cpu"
          # "temperature"
          # "memory"
        ];
      };

      # COMPONENTS -----------
      "custom/left-arrow" = {
        format = "";
        tooltip = false;
      };

      "custom/right-arrow" = {
        format = "";
        tooltip = false;
      };

      "ext/workspaces" = {
        on-click = "activate";
        all-outputs = true;
      };

      idle_inhibitor = {
        format = "{icon}";
        format-icons = {
          activated = "󰒳";
          deactivated = "󰒲";
        };
        tooltip = false;
      };

      "custom/hyprpaper-randomizer-cycle" = {
        format = "";
        tooltip = false;
        on-click = "hyprpaper-randomizer --cache-cycle";
        on-click-right = '' notify-send 'Active Cache' $(hyprpaper-randomizer --cache-list | grep "*" | cut -d " " -f2) '';
      };

      "custom/theme-switch" = {
        format = "{icon}";
        tooltip = false;
        return-type = "json";
        exec = let
          script = pkgs.writeShellScript "theme-status" ''
            STATE=$(cat $NIX_DOTFILES/home-manager/nix-styles/is-dark)
            if [ "$STATE" = "dark" ]; then
              echo '{"alt": "dark", "class": "dark-mode"}'
            else
              echo '{"alt": "light", "class": "light-mode"}'
            fi
          '';
        in "${script}";

        on-click = "setsid kitty --class floatingSmall -e theme-switch";
        on-click-right = "notify-send 'Active Theme:' $(cat $NIX_DOTFILES/home-manager/nix-styles/is-dark)";

        format-icons = {
          dark = "";  # Icon for dark mode bak:󰖔
          light = ""; # Icon for light mode
        };
      };

      keyboard-state = {
        numlock = true;
        capslock = true;
        scrolllock = true;
        format = {
          "numlock" = "N:{icon} ";
          "capslock" = "C:{icon} ";
          "scrolllock" = "S:{icon} ";
        };
        format-icons = {
            locked = "";
            unlocked = "";
        };
      };

      backlight = {
        device = "amdgpu_bl1";
        format = "{icon} {percent}%";
        format-icons = {
          default = [""];
        };
      };

      pulseaudio = {
        format = "{icon} {volume}%";
        tooltip = false;
        format-muted = " M";
        on-click = "pamixer -t";
        on-scroll-up = "pamixer -i 5";
        on-scroll-down = "pamixer -d 5";
        scroll-step = 5;
        format-icons = {
          headphone = "";
          hands-free = "";
          headset = "";
          phone = "";
          portable = "";
          car = "";
          default = [ "" "" ];
        };
      };

      "hyprland/window" = {
        separate-outputs = true;
        max-length = 100;
      };

      network = {
        interval = 1;
        format = "󰖩";
        format-ethernet = "󰈀";
        format-linked = "󰴳";
        format-disconnected = "󰖪";
        format-disabled = "󰖪";

        tooltip = true;
        tooltip-format = ''
          --- Device Info. ---
          Interface:       {ifname}
          Gateway:         {gwaddr}
          Address:         {ipaddr}/{cidr}
          IPv6:            {cidr6}
          ---  Connection  ---
          SSID:            {essid}
          Bitrate:         ↑ {bandwidthUpBits}
                           ↓ {bandwidthDownBits}
          Frequency:       {frequency} GHz
          Signal Strength: {signalStrength}%'';

        on-click = "pgrep 'gazelle' && pkill 'gazelle' || kitty --class 'gazelle' -e gazelle";
        on-click-right = "pgrep 'bandwhich' && pkill 'bandwhich' || kitty --class 'bandwhich' -e bandwhich";
      };

      bluetooth = {
        format-on = "󰂯";
        format-off = "󰂲";
        format-disabled = "󰂲";
        format-connected = "󰂯";
        #format-connected-battery = " {device_alias} {device_battery_percentage}%";

        tooltip-format = "{controller_alias}\t{controller_address}\n\n{num_connections} connected";
        tooltip-format-connected = "{controller_alias}\t{controller_address}\n\n{num_connections} connected\n\n{device_enumerate}";
        tooltip-format-enumerate-connected = "{device_alias}\t{device_address}";
        tooltip-format-enumerate-connected-battery = "{device_alias}\t 󰁹 {device_battery_percentage}%\t{device_address}";

        on-click = "pgrep 'bluetui' && pkill 'bluetui' || kitty --class 'bluetui' -e bluetui";
      };

      cpu = {
        interval = 10;
        format = "󰻠 {}%";
        max-length = 10;
        on-click = "";
      };

      memory = {
        interval = 30;
        format = "  {}%";
        format-alt = " {used:0.1f}G";
        max-length = 10;
      };

      battery = {
        interval = 1;
        format = "{icon} {capacity}%";
        format-charging = "{icon}󱐋{capacity}%";
        #format-plugged = "{icon}󰚥{capacity}%"; # https://github.com/Alexays/Waybar/pull/4616
        format-icons = [
          "󱊡" "󱊢" "󱊣"
        ];

        states = {
          "warning" = 30;
          "critical" = 15;
        };

        tooltip-format = "Battery at: {capacity}%\nEmpty in {time}";
        tooltip-format-plugged = "Battery at: {capacity}%\nEmpty in (estimating...)";
        tooltip-format-charging = "Battery at: {capacity}%\nFully charged in {time}";

        on-click = "battery-notifier";
      };

      mpris = {
        player = "spotify";
        interval = 0;

        format = "{player_icon}";
        format-playing = "{player_icon} {dynamic}";
        format-paused = "{player_icon} {artist} - {title} {status_icon}";
        format-stopped = "{player_icon}";
        dynamic-order = [ "artist" "title" "position" "length" ];

        tooltip = true;
        tooltip-format = "{player_icon} {artist} - {title}\n{album}\n{position}/{length}";

        player-icons.spotify = "";
        status-icons.paused = "⏸";

        on-click = "hyprctl dispatch 'hl.dsp.workspace.toggle_special(\"spotify\")'";
        on-click-right = "playerctl --player=spotify play-pause";
      };

      tray = {
        icon-size = 11;
        tooltip = false;
        spacing = 3;
      };

      "custom/notifications" = {
        format = "󰂚";
        tooltip = false;
        on-click = "pgrep '^(notify-history)$' && pkill '^(notify-history)$' || kitty --class 'notify-history' -e notify-history";
      };

      "custom/divider" = {
        format = "|";
        interval = "once";
        tooltip = false;
      };

      clock = {
        interval = 1;
        format = "{:%d - %H:%M}";
        tooltip-format = ''
          <big>|D {:%Y-%m-%d  |
          |T %H:%M:%S}    |</big>
          <tt><small>{calendar}</small></tt>'';

        calendar = {
          mode = "year";
          mode-mon-col = 3;
          weeks-pos = "right";

          format = {
            months = "<span color='#DDD8BB'><b>{}</b></span>";
            days = "<span color='#827F7A'><b>{}</b></span>";
            weeks = "<span color='#614A82'><b>W{}</b></span>";
            weekdays = "<span color='#CC6D00'><b>{}</b></span>";
            today = "<span color='#DDD8BB' background='#C84053'><b><u>{}</u></b></span>";
          };
        };

        actions = {
          on-click-right = "mode";
        };
      };

      "custom/powermenu" = {
        format = "⏻";
        tooltip = false;
        on-click = "wlogout-wrapper";
        on-click-right = "kitty --class btop -e 'btop'";
      };
    }];
  };
}
