{ self, config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption mapAttrs optional optionalString;
  inherit (config.nix-styles) colors;

  cfg = config.dro1dSystems.desktop.wm.hyprland;
  con = config.dro1dSystems;
  users = config.dro1dSystems.system.users.users;
  # use internal var here as the consumer is under home-manager
  # and competes for config (uwsm/env requires config.home)
  hostName = config.networking.hostName;

  darkFileContent = lib.strings.trim (builtins.readFile (self + /.is-dark));
  light-arg = if (config.dro1dSystems.desktop.wallpapers.allowAll) then "" else if (darkFileContent == "light") then "--light" else "--dark";
  opactiyOrDefault = val: if config.dro1dSystems.desktop.setup.transparency.enable then val else "1.0";
in
{
  options.dro1dSystems.desktop.wm.hyprland = {
    enable = mkEnableOption "Enable and setup the hyprland window manager.";

    uwsm = {
      enable = mkEnableOption "Enable UWSM.";
      autoStart = mkEnableOption "Autostart hyprland with UWSM.";
    };
  };

  config = mkIf cfg.enable {

    dro1dSystems = {
      desktop.isWayland = true;
      services.gnome-keyring.enable = true; # enable gnome keyring for secrets
    };

    environment = {
      sessionVariables = {
        XDG_CURRENT_DESKTOP = "Hyprland";
        XDG_SESSION_DESKTOP = "Hyprland";
      };
      systemPackages = [
        pkgs.grim
        pkgs.slurp

        pkgs.pipewire
        pkgs.wireplumber
        pkgs.playerctl

        pkgs.brightnessctl

        pkgs.nwg-look

        pkgs.hyprpicker
        pkgs.hyprpolkitagent
      ]
      ++ optional cfg.uwsm.enable pkgs.uwsm
      ;

      shellInit = mkIf (cfg.uwsm.enable && con.desktop.loginManagers.backend == "none") ''
        # add tmux check to stop attempting opening compositor on tmux launch
        if [ -z "$TMUX" ] && uwsm check may-start; then
          exec uwsm start hyprland.desktop
        fi
      '';
    };

    programs = {
      hyprland.enable = true;
      hyprland.withUWSM = false;

      uwsm = mkIf cfg.uwsm.enable {
        enable = true;
        waylandCompositors = let
          startScript = pkgs.writeShellScript "start-hyprland-uwsm" ''
            ${optionalString con.tools.hyprdynamicmonitors.enable "${pkgs.hyprdynamicmonitors}/bin/hyprdynamicmonitors prepare"}
            exec /run/current-system/sw/bin/start-hyprland
          '';

        in {
          hyprland = {
            prettyName = "Hyprland";
            comment = "Hyprland compositor managed by UWSM";
            binPath = startScript;
          };
        };
      };

      dconf.enable = mkIf cfg.uwsm.enable true;
    };

    home-manager.users = mapAttrs (username: u: { config, ... }: {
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
              accel_profile = if (con.system.isPortable) then "adaptive" else "flat";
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

              active_opacity = opactiyOrDefault "0.9";
              inactive_opacity = opactiyOrDefault "0.65";
              fullscreen_opacity = "1.0"; # 1.0 either way so skip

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
            M.pointerCursor = {
              name = "${con.desktop.setup.pointerCursor.name}",
              size = "${toString con.desktop.setup.pointerCursor.size}"
            }
            M.useStandardNames = ${if con.home.setup.useStandardNames then "true" else "false"}
            return M
          '';

          "bindings" = {
            content = ''
              ${builtins.readFile ./lua/hypr-binds.lua}

              -- Apps ---------------------------
              ${optionalString con.applications.anyrun.enable
                ''hl.bind(mod .. " + R", hl.dsp.exec_cmd("anyrun"))''
              }
              ${optionalString con.applications.waybar.enable
                ''hl.bind(mod .. " + W", hl.dsp.exec_cmd("pgrep 'waybar' && pkill 'waybar' || waybar"))''
              }
              ${optionalString con.tools.wlogout.enable
                ''hl.bind(mod .. " + P", hl.dsp.exec_cmd("wlogout-wrapper"))''
              }
              ${optionalString con.applications.qutebrowser.enable
                ''hl.bind(mod .. " + B", hl.dsp.exec_cmd("qutebrowser"))''
              }
              ${optionalString con.tools.clipse.enable
                ''hl.bind(mod .. " + SHIFT + V", hl.dsp.exec_cmd("kitty --class clipse -e 'clipse'"))''
              }
              ${optionalString con.applications.notify-history-tui.enable
                ''hl.bind(mod .. " + SHIFT + N", hl.dsp.exec_cmd("pgrep '^(notify-history)$' && pkill '^(notify-history)$' || kitty --class 'notify-history' -e notify-history"))''
              }
              -- --------------------------------

              -- Wallpaper Mgmt -----------------
              ${optionalString con.services.hyprpaper.randomizer.enable ''
                hl.bind(mod .. " + PERIOD",         hl.dsp.exec_cmd("hyprpaper-randomizer --fit-mode cover --multi --use-vertical ${light-arg}"))
                hl.bind(mod .. " + SHIFT + PERIOD", hl.dsp.exec_cmd("hyprpaper-randomizer --back"))
              ''}
              -- --------------------------------
            '';
            autoLoad = true;
          };

          # rules remain unaffected whether the match conditions exist or not
          # so just add whatever and dont care about conditionals like above
          "rules" = {
            content = (builtins.readFile ./lua/hypr-rules.lua);
            autoLoad = true;
          };

          "animations" = {
            content = (builtins.readFile ./lua/hypr-animations.lua);
            autoLoad = true;
          };

          "startup" = let
            lockOnStart = con.tools.hyprlock.enable && con.desktop.loginManagers.backend == "none";
            paperEnabled = con.services.hyprpaper.enable;
            randomizerEnabled = con.services.hyprpaper.randomizer.enable;
          in {
            content = ''
              hl.on("hyprland.start", function()

                  ${optionalString con.tools.clipse.enable
                    ''hl.exec_cmd("clipse -listen")''
                  }

                  ${optionalString con.applications.anyrun.enable
                    ''hl.exec_cmd("anyrun daemon")''
                  }

                  ${optionalString con.tools.hyprdynamicmonitors.enable
                    ''hl.exec_cmd("hyprdynamicmonitors run")''
                  }

                  ${
                    if !lockOnStart then
                      optionalString paperEnabled ''hl.exec_cmd("${pkgs.hyprpaper}/bin/hyprpaper")''
                    else if paperEnabled then
                      let
                        randomizerCmd = optionalString randomizerEnabled "hyprpaper-randomizer ${light-arg} --multi --use-vertical --fit-mode cover; ";
                      in
                      ''hl.exec_cmd("until systemctl --user is-active --quiet hyprpaper; do sleep 0.15; done && ${randomizerCmd}sleep 0.1; ${pkgs.hyprlock}/bin/hyprlock")''
                    else
                      ''hl.exec_cmd("${pkgs.hyprlock}/bin/hyprlock")''
                  }

                  ${optionalString con.applications.waybar.enable
                    ''hl.exec_cmd("pgrep 'waybar' || waybar")''
                  }

                  hl.exec_cmd("systemctl --user start hyprpolkitagent")

                  ${optionalString con.services.tailscale.enable
                    ''hl.exec_cmd("tailscale systray")''
                  }

                  ${optionalString (con.services.proton-vpn.enable && con.services.proton-vpn.gui.enable && con.services.proton-vpn.gui.autoStart)
                    ''hl.exec_cmd("protonvpn-app --start-minimized")''
                  }

                  ${optionalString con.applications.synology-drive.enable
                    ''hl.exec_cmd("QT_STYLE_OVERRIDE=Fusion QT_QPA_PLATFORM=xcb synology-drive autostart")''
                  }

                  ${optionalString con.applications.qutebrowser.enable
                    # autostart qutebrowser to avoid long cold start times
                    ''hl.exec_cmd("qutebrowser --nowindow")''
                  }
              end)
            '';
            autoLoad = true;
          };

        };

        extraConfig = ''
          ${optionalString con.tools.hyprdynamicmonitors.enable
            ''require("monitors")''
          }
        '';

      };

      # set hyprland portals explicitly
      xdg = {
        portal = {
          # ensure enabled
          enable = true;

          config.common = {
            "org.freedesktop.impl.portal.GlobalShortcuts" = [ "hyprland" ];
            "org.freedesktop.impl.portal.Screenshot" = [ "hyprland" ];
            "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
          };
        };

        configFile."uwsm/env".source = mkIf cfg.uwsm.enable "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
      };
    }) users;
  };
}
