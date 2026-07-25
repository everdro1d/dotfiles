{ self, hostName, config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;
  inherit (config.nix-styles) colors;

  cfg = config.dro1dSystems.desktop.wm.hyprland;
  users = config.dro1dSystems.users.users;

  darkFileContent = lib.strings.trim (builtins.readFile (self + ./.is-dark));
  light-arg = if (config.dro1dSystems.desktop.wallpapers.allowAll) then "" else if (darkFileContent == "light") then "--light" else "--dark";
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
      isWayland = true;
      services.gnome-keyring.enable = true; # enable gnome keyring for secrets
    };

    environment = {
      systemPackages = [
        pkgs.grim
        pkgs.slurp

        pkgs.pipewire
        pkgs.wireplumber
        pkgs.playerctl

        pkgs.nwg-look

        pkgs.hyprpicker
        pkgs.hyprpolkitagent
      ]
      ++ lib.optional cfg.uwsm.enable pkgs.uwsm
      ;

      shellInit = mkIf cfg.uwsm.enable ''
        # add tmux check to stop attempting opening compositor on tmux launch
        if [ -z "$TMUX" ] && uwsm check may-start; then
          exec uwsm start hyprland.desktop
        fi
      '';
    };

    programs = {
      hyprland.enable = true;

      uwsm = mkIf cfg.uwsm.enable {
        enable = true;
        waylandCompositors = let
          cmd = "${lib.optionalString config.dro1dSystems.tools.hyprdynamicmonitors.enable "${pkgs.hyprdynamicmonitors}/bin/hyprdynamicmonitors prepare; "}/run/current-system/sw/bin/start-hyprland";
        in {
          hyprland = {
            prettyName = "Hyprland";
            comment = "Hyprland compositor managed by UWSM";
            binPath = cmd;
          };
        };
      };

      dconf.enable = mkIf cfg.uwsm.enable true;

    };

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
            M.pointerCursor = {
              name = ${config.dro1dSystems.desktop.setup.pointerCursor.name},
              size = ${config.dro1dSystems.desktop.setup.pointerCursor.size}
            }
            M.useStandardNames = ${config.dro1dSystems.home.setup.useStandardNames}
            return M
          '';

          "bindings" = {
            content = (builtins.readFile ./lua/hypr-binds.lua) ++ ''

              -- Apps ---------------------------
              ${lib.optionalString config.dro1dSystems.applications.anyrun.enable
                ''hl.bind(mod .. " + R", hl.dsp.exec_cmd("anyrun"))''
              }
              ${lib.optionalString config.dro1dSystems.applications.waybar.enable
                ''hl.bind(mod .. " + W", hl.dsp.exec_cmd("pgrep 'waybar' && pkill 'waybar' || waybar"))''
              }
              ${lib.optionalString config.dro1dSystems.tools.wlogout.enable
                ''hl.bind(mod .. " + P", hl.dsp.exec_cmd("wlogout-wrapper"))''
              }
              ${lib.optionalString config.dro1dSystems.applications.qutebrowser.enable
                ''hl.bind(mod .. " + B", hl.dsp.exec_cmd("qutebrowser"))''
              }
              ${lib.optionalString config.dro1dSystems.tools.clipse.enable
                ''hl.bind(mod .. " + SHIFT + V", hl.dsp.exec_cmd("kitty --class clipse -e 'clipse'"))''
              }
              ${lib.optionalString config.dro1dSystems.applications.notify-history-tui.enable
                ''hl.bind(mod .. " + SHIFT + N", hl.dsp.exec_cmd("pgrep '^(notify-history)$' && pkill '^(notify-history)$' || kitty --class 'notify-history' -e notify-history"))''
              }
              -- --------------------------------

              -- Wallpaper Mgmt -----------------
              ${lib.optionalString config.dro1dSystems.services.hyprpaper.randomizer.enable ''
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

          "startup" = {
            content = ''
              hl.on("hyprland.start", function()

                  ${lib.optionalString config.dro1dSystems.services.gnome-keyring.enable
                    ''hl.exec_cmd("echo -n $(cat ~/.keyring-pass) | gnome-keyring-daemon --replace --unlock --components=secrets")''
                  }

                  ${lib.optionalString config.dro1dSystems.desktop.setup.pointerCursor.enable
                    ''hl.exec_cmd("sleep 0.2 && hyprctl setcursor ${config.dro1dSystems.desktop.setup.pointerCursor.name} ${config.dro1dSystems.desktop.setup.pointerCursor.size}")''
                  }

                  ${lib.optionalString config.dro1dSystems.tools.clipse.enable
                    ''hl.exec_cmd("clipse -listen")''
                  }

                  ${lib.optionalString config.dro1dSystems.applications.anyrun.enable
                    ''hl.exec_cmd("anyrun daemon")''
                  }

                  ${lib.optionalString config.dro1dSystems.tools.hyprdynamicmonitors.enable
                    ''hl.exec_cmd("hyprdynamicmonitors run")''
                  }

                  ${lib.optionalString (config.dro1dSystems.services.hyprpaper.enable && !config.dro1dSystems.tools.hyprlock.enable)
                    ''hl.exec_cmd("${pkgs.hyprpaper}/bin/hyprpaper")''
                  }

                  ${lib.optionalString (config.dro1dSystems.services.hyprpaper.enable && config.dro1dSystems.tools.hyprlock.enable)
                    ''hl.exec_cmd("until systemctl --user is-active --quiet hyprpaper; do sleep 0.1; done sleep 0.1; ${pkgs.hyprlock}/bin/hyprlock")''
                  }

                  ${lib.optionalString (config.dro1dSystems.services.hyprpaper.randomizer.enable && config.dro1dSystems.tools.hyprlock.enable)
                    ''hl.exec_cmd("until systemctl --user is-active --quiet hyprpaper; do sleep 0.1; done && hyprpaper-randomizer ${light-arg} --multi --use-vertical --fit-mode cover; sleep 0.1; ${pkgs.hyprlock}/bin/hyprlock")''
                  }

                  ${lib.optionalString (!config.dro1dSystems.services.hyprpaper.enable && config.dro1dSystems.tools.hyprlock.enable)
                    ''hl.exec_cmd("${pkgs.hyprlock}/bin/hyprlock")''
                  }

                  ${lib.optionalString config.dro1dSystems.applications.waybar.enable
                    ''hl.exec_cmd("pgrep 'waybar' || waybar")''
                  }

                  hl.exec_cmd("systemctl --user start hyprpolkitagent")

                  ${lib.optionalString config.dro1dSystems.services.tailscale.enable
                    ''hl.exec_cmd("tailscale systray")''
                  }

                  ${lib.optionalString (config.dro1dSystems.services.protonvpn.gui.enable && config.dro1dSystems.services.protonvpn.gui.autoStart)
                    ''hl.exec_cmd("protonvpn-app --start-minimized")''
                  }

                  ${lib.optionalString config.dro1dSystems.applications.synology-drive.enable
                    ''hl.exec_cmd("QT_STYLE_OVERRIDE=Fusion QT_QPA_PLATFORM=xcb synology-drive autostart")''
                  }
              end)
            '';
            autoLoad = true;
          };

        };

        extraConfig = ''
          ${lib.optionalString config.dro1dSystems.tools.hyprdynamicmonitors.enable
            ''require("monitors")''
          }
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

        configFile."uwsm/env".source = mkIf cfg.uwsm.enable "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
      };
    }) users;
  };
}
