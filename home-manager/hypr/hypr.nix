{ ... }:

{
  wayland.windowManager.hyprland = {
    enable = true;

    systemd.enable = false;
    systemd.variables = [ "--all" ];

    package = null;
    portalPackage = null;

    settings = {
      exec-once = [
        "echo -n $(cat ~/.keyring-pass) | gnome-keyring-daemon --replace --unlock --components=secrets"

        "sleep 0.2 && hyprctl setcursor Vimix-cursors 20"

        "clipse -listen"
        "anyrun daemon"
        "hyprdynamicmonitors run"
        "hyprpaper"
        "sleep 0.125 && hyprpaper-randomizer"

        "sleep 0.35 && hyprlock"

        "pgrep 'waybar' || waybar"
        "systemctl --user start hyprpolkitagent"

        "protonvpn-app"
        "QT_STYLE_OVERRIDE=Fusion QT_QPA_PLATFORM=xcb synology-drive autostart"
      ];

      layerrule = [
        "ignore_alpha 0,match:namespace waybar"

        "blur on,match:namespace wlogout"
        "blur on,match:namespace wlogout-wrapper"
        "blur on,match:namespace logout_dialog"
      ];

      windowrule = let
        winSize = {
          # Calculate floating window size based on terminal cell sizing
          # in reference to another window.
          # 1. Pick a window size and launch
          # 2. Note window size and current cell size
          # 3. Resize window and note down new cell size
          # 4. Scale each input x, y based on original and target values
          #
          # X = x * (A1 / B1) | 50 * (622 / 66) ~= 472
          # Y = y * (A2 / B2) | 25 * (652 / 30) ~= 542
          #
          # Where:
          #   A1, A2 = reference window size
          #   B1, B2 = reference cell size
          #   x, y   = new cell size
          #   X, Y   = new window size
          extraSmall = "472 542";
          small = "622 652";
          medium = "922 652";
          large = "1125 685";
          downscaleFullscreen = "1280 800";
          fullscreen = "1920 1200";
          upscaleFullscreen = "3840 2400";
        };
      in [
        # disallow maximize requests from applications
        "match:class .*, suppress_event maximize"

        # ghost window fix (no class, no title, no focus.)
        "match:class ^$ match:title ^$ match:xwayland 1 match:floating 1 match:fullscreen 0 match:pinned 0, no_focus on"

        # --- any float classes ---
        "match:class (floatingMedium), float on, size ${winSize.medium}"


        # --- utility tools ---
        "match:class (clipse), float on, size ${winSize.small}"
        "match:class (bluetui), float on, size ${winSize.small}"
        "match:class (gazelle), float on, size ${winSize.medium}"
        "match:class (bandwhich), float on, size ${winSize.large}"
        "match:class (btop), float on, size ${winSize.large}"
        "match:class (bashmount), float on, size ${winSize.medium}"

        # --- tui games ---
        "match:class (tetris), float on, size ${winSize.extraSmall}"

        # --- apps ---
        "match:class ^(firefox)$, opaque on"
        "match:class ^(org.qutebrowser.qutebrowser)$, opaque on"
        "match:class ^(vivaldi-stable)$, opaque on"
        "match:class ^(qimgv)$, float on, opaque on"
        "match:class ^(vlc)$, opaque on"
        "match:title ^(Proton Pass)$, opaque on, float on, size ${winSize.medium}"

        "match:class ^(spotify)$, opaque on, workspace special:spotify silent"

        # account for waybar height and screen clipping on right and bottom sides
        "match:class ^(notify-history)$, float on, size (monitor_w*0.30) (monitor_h-27), move ((monitor_w*0.70)-3) (25)"
      ];

      "$mod" = "SUPER";

      bind = [
        "$mod, Q, exec, kitty"
        "$mod, C, killactive"
        "$mod, M, exit"

        "$mod, V, togglefloating"
        "$mod SHIFT, V, exec, kitty --class clipse -e 'clipse'"
        "$mod SHIFT, N, exec, pgrep 'notify-history' && pkill 'notify-history' || kitty --class 'notify-history' -e notify-history"
        "$mod SHIFT, P, exec, hyprpicker -a"

        "$mod, R, exec, anyrun"
        "$mod, W, exec, pgrep 'waybar' && pkill 'waybar' || waybar"
        "$mod, P, exec, wlogout-wrapper"
        "$mod, J, togglesplit"
        "$mod, B, exec, qutebrowser"

        "$mod SHIFT, period, exec, hyprpaper-randomizer --back"
        "$mod, period, exec, hyprpaper-randomizer"

        "$mod, left, movefocus, l"
        "$mod, right, movefocus, r"
        "$mod, up, movefocus, u"
        "$mod, down, movefocus, d"

        "$mod, S, togglespecialworkspace, magic"
        "$mod SHIFT, S, movetoworkspace, special:magic"

        "$mod SHIFT, left, swapwindow, l"
        "$mod SHIFT, right, swapwindow, r"
        "$mod SHIFT, up, swapwindow, u"
        "$mod SHIFT, down, swapwindow, d"

      ]
      ++ (
        #workspaces
        builtins.concatLists (builtins.genList (i:
            let ws = i + 1;
            in [
              "$mod, code:1${toString i}, workspace, ${toString ws}"
              "$mod SHIFT, code:1${toString i}, movetoworkspace, ${toString ws}"
            ]
          )
        9)
      );

      bindm = [
        "$mod, mouse:272, movewindow"
        "$mod, mouse:273, resizewindow"
      ];

      bindel = [
        ",XF86AudioRaiseVolume, exec, wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
        ",XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        ",XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
        ",XF86AudioMicMute, exec, wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
        ",XF86MonBrightnessUp, exec, brightnessctl -e4 -n2 set 5%+"
        ",XF86MonBrightnessDown, exec, brightnessctl -e4 -n2 set 5%-"
      ];

      bindl = [
        ", XF86AudioNext, exec, playerctl next"
        ", XF86AudioPause, exec, playerctl play-pause"
        ", XF86AudioPlay, exec, playerctl play-pause"
        ", XF86AudioPrev, exec, playerctl previous"
      ];

      input = {
        numlock_by_default = true;
      };

      cursor = {
        inactive_timeout = 3;
      };

      general = {
        gaps_in = 0; #2
        gaps_out = 0; #5

        border_size = 1;

        "col.active_border" = "rgba(DDD8BBFF) rgba(DDD8BBEE) 45deg";
        "col.inactive_border" = "rgba(614A82EE)";

        resize_on_border = true;

        allow_tearing = false;

        layout = "dwindle";
      };

      decoration = {
        rounding = 2;
        rounding_power = 4;

        active_opacity = "0.9";
        inactive_opacity = "0.65";

        blur = {
          enabled = true;
          size = 3;
          passes = 1;
          ignore_opacity = true;
          popups = true;
          popups_ignorealpha = 0.6;
        };

        shadow = {
          enabled = true;
          range = 3;
          render_power = 3;
          color = "rgba(1a1a1aee)";
        };
      };

      animations = {
        enabled = true;

        bezier = [
          "easeOutQuint,0.23,1,0.32,1"
          "easeOutQuint,0.23,1,0.32,1"
          "easeInOutCubic,0.65,0.05,0.36,1"
          "linear,0,0,1,1"
          "almostLinear,0.5,0.5,0.75,1.0"
          "quick,0.15,0,0.1,1"
        ];

        animation = [
          "global, 1, 5, default"
          "border, 1, 5, easeOutQuint"
          "windows, 1, 2, easeOutQuint"
          "windowsIn, 1, 2, easeOutQuint, popin 87%"
          "windowsOut, 1, 1, linear, popin 87%"
          "fadeIn, 1, 1, almostLinear"
          "fadeOut, 1, 1, almostLinear"
          "fade, 1, 3, quick"
          "layers, 1, 3, easeOutQuint"
          "layersIn, 1, 4, easeOutQuint, fade"
          "layersOut, 1, 1, linear, fade"
          "fadeLayersIn, 1, 1, almostLinear"
          "fadeLayersOut, 1, 1, almostLinear"
          "workspaces, 1, 1, almostLinear, fade"
          "workspacesIn, 1, 1, almostLinear, fade"
          "workspacesOut, 1, 1, almostLinear, fade"
        ];
      };

      misc = {
        disable_hyprland_logo = true;
        disable_splash_rendering = true;
      };

    };

    #plugins = {
    #  pkgs.hyprlandPlugins.<plugin>
    #};

    extraConfig = ''
      source = ./monitors.conf

      # Fixes pixelation issues related to fractional scaling for xwayland apps
      xwayland {
         force_zero_scaling = true
      }

    '';

  };

}
