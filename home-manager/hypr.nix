{config, pkgs, ...}:

{
  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;

    settings = {
      monitor = [
        # builtin
        "eDP-1,preferred,auto,1.5"

	# workroom K
	"desc:ViewSonic Corporation VA2855 SERIES U2W183860190,preferred,auto,1.5"
	"desc:Dell Inc. DELL P2319H 9KYM8L3,preferred,auto,1.5"
      ];

      exec-once = [
        "clipse -listen"
        "waybar" 
        "hyprpaper"
        "systemctl --user start hyprpolkitagent"
      ];

      layerrule = [
        "ignorezero,waybar"
      ];

      windowrule = [
        "suppressevent maximize, class:.*"
	"nofocus,class:^$,title:^$,xwayland:1,floating:1,fullscreen:0,pinned:0"
      ];

      windowrulev2 = [
        "float,class:(clipse)"
        "size 622 652,class:(clipse)"
	
	"opaque,class:^(firefox)$"
      ];

      "$mod" = "SUPER";

      bind = [
	"$mod, Q, exec, kitty"
	"$mod, C, killactive"
	"$mod, M, exit"
	"$mod, V, togglefloating"
	"$mod SHIFT, V, exec, kitty --class clipse -e 'clipse'"
	"$mod, R, exec, anyrun"
	"$mod, P, exec, wlogout"
	"$mod, J, togglesplit"
	"$mod, F, exec, firefox"
	"$mod, A, exec, kitty --class superfile -e 'superfile'"

	"$mod, left, movefocus, l"
	"$mod, right, movefocus, r"
	"$mod, up, movefocus, u"
	"$mod, down, movefocus, d"

	"$mod, S, togglespecialworkspace, magic"
	"$mod SHIFT, S, movetoworkspace, special:magic"

        "$mod SHIFT, left, workspace, e-1"
        "$mod SHIFT, right, workspace, e+1"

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

      general = {
        gaps_in = 2;
	gaps_out = 5;

	border_size = 2;

	"col.active_border" = "rgba(3C467AFF) rgba(3C47DDEE) 45deg";
	"col.inactive_border" = "rgba(08245D59)";

	resize_on_border = true;

	allow_tearing = false;

	layout = "dwindle";
      };

      decoration = {
        rounding = 2;
	rounding_power = 4;

        active_opacity = "0.8";
	inactive_opacity = "0.5";

        blur = {
          enabled = true;
	  size = 3;
	  passes = 1;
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
          "global, 1, 10, default"
          "border, 1, 5.39, easeOutQuint"
          "windows, 1, 4.79, easeOutQuint"
          "windowsIn, 1, 4.1, easeOutQuint, popin 87%"
          "windowsOut, 1, 1.49, linear, popin 87%"
          "fadeIn, 1, 1.73, almostLinear"
          "fadeOut, 1, 1.46, almostLinear"
          "fade, 1, 3.03, quick"
          "layers, 1, 3.81, easeOutQuint"
          "layersIn, 1, 4, easeOutQuint, fade"
          "layersOut, 1, 1.5, linear, fade"
          "fadeLayersIn, 1, 1.79, almostLinear"
          "fadeLayersOut, 1, 1.39, almostLinear"
          "workspaces, 1, 1.94, almostLinear, fade"
          "workspacesIn, 1, 1.21, almostLinear, fade"
          "workspacesOut, 1, 1.94, almostLinear, fade"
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

    systemd.variables = [ "--all" ];
  };


}
