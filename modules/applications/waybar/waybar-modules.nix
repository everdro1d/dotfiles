{
  self,
  config,
  lib,
  pkgs,
  ...
}:
# https://www.nerdfonts.com/cheat-sheet
# symbol lookup
let
  inherit (config.nix-styles) colors;

  darkFileContent = lib.strings.trim (builtins.readFile (self + /.is-dark));
  light-arg =
    if config.dro1dSystems.desktop.wallpapers.allowAll then
      ""
    else if (darkFileContent == "light") then
      "--light"
    else
      "--dark";
in
{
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
    on-click = "hyprpaper-randomizer --lock";
    on-click-middle = "pgrep '^(hyprpaper)$' && systemctl --user stop hyprpaper.service || systemctl --user start hyprpaper.service; sleep 1; hyprpaper-randomizer --fit-mode cover --multi --use-vertical ${light-arg}";
    on-scroll-up = "hyprpaper-randomizer --cache-cycle --fit-mode cover --multi --use-vertical ${light-arg}";
    on-click-right = ''notify-send 'Active Cache' $(hyprpaper-randomizer --cache-list | grep "*" | cut -d " " -f2) '';
  };

  "custom/theme-switch" = {
    format = "{icon}";
    tooltip = false;
    return-type = "json";
    exec =
      let
        script = pkgs.writeShellScript "theme-status" ''
          STATE=$(cat $FLAKE/.is-dark)
          if [ "$STATE" = "dark" ]; then
            echo '{"alt": "dark", "class": "dark-mode"}'
          else
            echo '{"alt": "light", "class": "light-mode"}'
          fi
        '';
      in
      "${script}";

    on-click = "setsid kitty --class floatingSmall -e theme-switch";
    on-click-right = "notify-send 'Active Theme:' $(cat $FLAKE/.is-dark)";

    format-icons = {
      dark = ""; # Icon for dark mode bak:󰖔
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
      default = [ "" ];
    };
  };

  wireplumber = {
    states = {
      low = 5;
      high = 50;
    };

    format-muted = " M";
    format = " {volume}%";
    format-low = " {volume}%";
    format-high = " {volume}%";

    scroll-step = 5;
    on-scroll-up = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+";
    on-scroll-down = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";

    on-click = "pgrep '^(wiremix)$' && pkill '^(wiremix)$' || kitty --class floatingLarge -e wiremix --tab output";
    on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";

    tooltip = true;
    tooltip-format = "{node_name}: {source_desc}";
  };

  # pulseaudio = {
  #   format = "{icon} {volume}%";
  #   tooltip = false;
  #   format-muted = " M";
  #   on-click = "pamixer -t";
  #   on-scroll-up = "pamixer -i 5";
  #   on-scroll-down = "pamixer -d 5";
  #   scroll-step = 5;
  #   format-icons = {
  #     headphone = "";
  #     hands-free = "";
  #     headset = "";
  #     phone = "";
  #     portable = "";
  #     car = "";
  #     default = [ "" "" ];
  #   };
  # };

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
      "󱊡"
      "󱊢"
      "󱊣"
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
    interval = 1;

    format = "{player_icon}";
    format-playing = "{player_icon} {dynamic}";
    format-paused = "{player_icon} {artist} - {title} {status_icon}";
    format-stopped = "{status_icon}";
    format-disconnected = "{status_icon}";
    dynamic-order = [
      "artist"
      "title"
      "position"
      "length"
    ];

    tooltip = true;
    tooltip-format = "{player_icon} {artist} - {title}\n{album}\n{position}/{length}";

    player-icons = {
      spotify = "";
      default = "󰝚";
    };

    status-icons = {
      paused = "⏸";
      stopped = "󰝛";
      disconnected = "󰝛";
    };

    on-click = "playerctl --player=spotify play-pause";
    on-click-right = "hyprctl dispatch 'hl.dsp.workspace.toggle_special(\"spotify\")'; pgrep 'spotify' || spotify";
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
    timezone = "America/Regina"; # replace with config read when waybar updates to match new tzdata: ${config.time.timeZone}
    tooltip-format = ''
      <big>|D {:%Y-%m-%d  |
      |T %H:%M:%S}    |</big>
      <tt><small>{calendar}</small></tt>
    '';

    calendar = {
      mode = "year";
      mode-mon-col = 3;
      weeks-pos = "right";

      format = {
        months = "<span color='${colors.hex.foreground}'><b>{}</b></span>";
        days = "<span color='${colors.hex.active-tab-foreground}'><b>{}</b></span>";
        weeks = "<span color='${colors.hex.color5}'><b>W{}</b></span>";
        weekdays = "<span color='${colors.hex.color16}'><b>{}</b></span>";
        today = "<span color='${colors.hex.foreground}' background='${colors.hex.color1}'><b><u>{}</u></b></span>";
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
    on-click-right = "pgrep '^(btop)$' && pkill '^(btop)$' || kitty --class btop -e 'btop'";
  };
}
