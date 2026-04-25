{ config, pkgs, ...}:

{
  wayland.windowManager.hyprland = {
    enable = true;

    systemd.enable = false;
    systemd.variables = [ "--all" ];

    package = null;
    portalPackage = null;

    settings = {
      exec-once = [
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
        "ignorezero,waybar"

        "blur,wlogout"
        "blur,wlogout-wrapper"
        "blur,logout_dialog"
      ];

      windowrule = [
        "suppressevent maximize, class:.*"
        "nofocus,class:^$,title:^$,xwayland:1,floating:1,fullscreen:0,pinned:0"
      ];

      windowrulev2 = let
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
        # --- utility tools ---
        "float,class:(clipse)"
        "size ${winSize.small},class:(clipse)"

        "float,class:(bluetui)"
        "size ${winSize.small},class:(bluetui)"

        "float,class:(gazelle)"
        "size ${winSize.medium},class:(gazelle)"

        "float,class:(bandwhich)"
        "size ${winSize.large},class:(bandwhich)"

        "float,class:(btop)"
        "size ${winSize.large},class:(btop)"

        "float,class:(qimgv)"

        "float,class:(tplay)"
        "size ${winSize.upscaleFullscreen},class:(tplay)"

        "float,class:(bashmount)"
        "size ${winSize.medium},class:(bashmount)"

        # --- tui games ---
        "float,class:(tetris)"
        "size ${winSize.extraSmall},class:(tetris)"

        # --- apps ---
        "opaque,class:^(firefox)$"
        "opaque,class:^(org.qutebrowser.qutebrowser)$"
        "opaque,class:^(vivaldi-stable)$"
        "opaque,class:^(qimgv)$"
        "opaque,class:^(vlc)$"
        "opaque,class:^(tplay)$"

        "opaque,class:^(spotify)$"
        "workspace special:spotify silent,class:^(spotify)$"
      ];

      "$mod" = "SUPER";

      bind = [
        "$mod, Q, exec, kitty"
        "$mod, C, killactive"
        "$mod, M, exit"

        "$mod, V, togglefloating"
        "$mod SHIFT, V, exec, kitty --class clipse -e 'clipse'"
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
