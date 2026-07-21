{ self, hostName, config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkOption mkEnableOption mapAttrs types;
  inherit (config.nix-styles) colors;

  cfg = config.dro1dSystems.desktop.wm.hyprland;
  users = config.dro1dSystems.users.users;

  darkFileContent = lib.strings.trim (builtins.readFile (self + ./.is-dark));
  light-arg = if (config.dro1dSystems.desktop.wallpapers.allowAll) then "" else if (darkFileContent == "light") then "--light" else "--dark";
in
{
  options.dro1dSystems.desktop.wm.hyprland = {
    enable = mkEnableOption "Enable and setup the hyprland window manager.";

  };

  config = mkIf cfg.enable {
    environment.systemPackages = [ ];

    home-manager.users = mapAttrs (username: u: {
      wayland.windowManager.hyprland = {
        enable = true;
        configType = "lua";

        systemd.enable = false;
        systemd.variables = [ "--all" ];

        package = null;

        settings = {
          config = {

            input = {
              numlock_by_default = true;
              accel_profile = if (config.dro1dSystems.isPortable) then "" else "flat";
            };

            cursor = {
              inactive_timeout = 3;
              no_hardware_cursors = 1;
              persistent_warps = true;
              warp_on_change_workspace = 1;
              warp_on_toggle_special = 1;
            };

            general = {
              gaps_in = 0;  #2
              gaps_out = 0; #5

              border_size = 1;

              col = {
                active_border = "rgba(${colors.inner.hex.active-tab-foreground}FF)";
                inactive_border = "rgba(${colors.inner.hex.inactive-tab-background}EE)";
              };

              resize_on_border = true;

              allow_tearing = false;

              layout = "dwindle";
            };

            decoration = {
              rounding = 2;
              rounding_power = 4;

              active_opacity = "0.9";
              inactive_opacity = "0.65";
              fullscreen_opacity = "1.0";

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

            misc = {
              disable_hyprland_logo = true;
              disable_splash_rendering = true;
              background_color = "0x${colors.inner.hex.background}";
            };

            binds = {
              workspace_center_on = 1;
            };

            # Fixes pixelation issues related to fractional scaling for xwayland apps
            xwayland = {
               force_zero_scaling = true;
            };

            ecosystem = {
              no_update_news = true;
              no_donation_nag = true;
            };

          };
        };

        extraLuaFiles = {
          "vars" = ''
            local M = {}
            M.light_arg = "${light-arg}"
            M.host_name = "${hostName}"
            return M
          '';

          "bindings" = {
            content = (builtins.readFile ./lua/hypr-binds.lua);
            autoLoad = true;
          };

          "rules" = {
            content = (builtins.readFile ./lua/hypr-rules.lua);
            autoLoad = true;
          };

          "animations" = {
            content = (builtins.readFile ./lua/hypr-animations.lua);
            autoLoad = true;
          };

          "startup" = {
            content = ''
              hl.on("hyprland.start", function()
                  ${lib.optionalString config.dro1dSystems.services.gnome-keyring.enable
                    ''hl.exec_cmd("echo -n $(cat ~/.keyring-pass) | gnome-keyring-daemon --replace --unlock --components=secrets")''
                  }
                  hl.exec_cmd("sleep 0.2 && hyprctl setcursor Vimix-cursors 20")
                  hl.exec_cmd("clipse -listen")
                  hl.exec_cmd("anyrun daemon")
                  hl.exec_cmd("hyprdynamicmonitors run")
                  hl.exec_cmd("until systemctl --user is-active --quiet hyprpaper; do sleep 0.1; done && ${pkgs.hyprlock}/bin/hyprlock")
                  hl.exec_cmd("pgrep 'waybar' || waybar")
                  hl.exec_cmd("systemctl --user start hyprpolkitagent")
                  hl.exec_cmd("tailscale systray")
              --    hl.exec_cmd("protonvpn-app --start-minimized")
                  hl.exec_cmd("QT_STYLE_OVERRIDE=Fusion QT_QPA_PLATFORM=xcb synology-drive autostart")
              end)
            '';
            autoLoad = true;
          };

        };

        extraConfig = ''
          require("monitors")
        '';

      };

      # set hyprland portals explicitly
      xdg.portal = {
        # ensure enabled
        enable = true;

        config.common = {
          "org.freedesktop.impl.portal.GlobalShortcuts" = [ "hyprland" ];
          "org.freedesktop.impl.portal.Screenshot" = [ "hyprland" ];
          "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
        };
      };
    }) users;
  };
}
