{ config, ... }:
let
  inherit (config.nix-styles) colors;
in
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

        "tailscale systray" # LAN connection issue solved via allowing LAN in proton
        "protonvpn-app --start-minimized "

        "QT_STYLE_OVERRIDE=Fusion QT_QPA_PLATFORM=xcb synology-drive autostart"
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

        "col.active_border" = "rgba(${colors.inner.hex.active-tab-foreground}FF) rgba(${colors.inner.hex.active-tab-foreground}EE) 45deg";
        "col.inactive_border" = "rgba(${colors.inner.hex.inactive-tab-background}EE)";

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
          color = "rgba(${colors.inner.hex.color0}ee)";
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

  home.file.".config/hypr/hyprpaper.conf".source = ./../raw/hypr/hyprpaper.conf;

}
