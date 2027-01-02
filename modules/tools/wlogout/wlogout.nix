{
  self,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mapAttrs mkEnableOption;

  cfg = config.dro1dSystems.tools.wlogout;
  users = config.dro1dSystems.system.users.users;

  size = if config.dro1dSystems.system.isPortable then "-T 200 -B 150" else "-T 250 -B 200";
  wlogout-wrapper = pkgs.writeShellScriptBin "wlogout-wrapper" ''
    pgrep -x "wlogout" >/dev/null || exec ${pkgs.wlogout}/bin/wlogout --buttons-per-row 5 -c 0 -r 0 -L 60 -R 60 ${size} -p layer-shell -s -n
  '';
in
{
  options.dro1dSystems.tools.wlogout.enable = mkEnableOption "Enable wlogout.";

  config = mkIf cfg.enable {
    environment = {
      systemPackages = with pkgs; [
        wlogout
        wlogout-wrapper
      ];
    };

    home-manager.users = mapAttrs (_username: _u: {
      programs.wlogout = {
        enable = true;

        layout = [
          {
            label = "lock";
            action = "loginctl lock-session";
            text = "Lock";
            keybind = "l";
            height = 1;
          }
          {
            label = "logout";
            action = "loginctl terminate-user $USER";
            text = "Logout";
            keybind = "e";
            height = 1;
          }
          {
            label = "suspend";
            action = "systemctl suspend";
            text = "Sleep";
            keybind = "s";
            height = 1;
          }
          {
            label = "shutdown";
            action = "systemctl poweroff";
            text = "Shutdown";
            keybind = "p";
            height = 1;
          }
          {
            label = "reboot";
            action = "systemctl reboot";
            text = "Reboot";
            keybind = "r";
            height = 1;
          }
        ];

        style =
          let
            inherit (config.nix-styles) colors;

            # icons are colored in image, so separate by directory
            # add theme name if using more than one theme for each mode
            dir = if config.nix-styles.isDark then "dark" else "light";

            # kanagawa-wave bg color and black color are highly similar, use color8 for contrast when dark
            bg = if config.nix-styles.isDark then colors.inner.rgb.color8 else colors.inner.rgb.background;
          in
          ''
            @define-color foreground ${colors.hex.foreground};
            @define-color background rgba(${bg},0.8);
            @define-color background-darker rgba(${colors.inner.rgb.color0},0.8);
            @define-color background-lighter rgba(${bg},0.7);
            @define-color background-selected rgba(${colors.inner.rgb.selection-background},0.9);

            window {
              font-family: ${config.dro1dSystems.desktop.fonts.default.name}, monospace;
              font-size: ${toString (config.dro1dSystems.desktop.fonts.default.size * 2)};
              color: @foreground;
              background-color: @background-darker;
            }

            button {
              color: @foreground;

              background-repeat: no-repeat;
              background-position: center;
              background-size: 50%;
              background-color: @background;

              margin: 2px;
              padding-top: 100px;
              padding-bottom: 50px;

              min-width: 150px;

              border: none;
              border-radius: 20px 20px 20px 20px;

              box-shadow: none;
              text-shadow: none;

              transition: background-color 0.2s ease-in-out;
            }

            button:hover {
              background-color: @background-lighter;
              outline-style: none;
            }

            button:focus, button:active {
              background-color: @background-selected;
              outline-style: none;
            }

            #lock {
                background-image: image(url("${self}/modules/tools/wlogout/icons/${dir}/lock.png"));
            }

            #logout {
                background-image: image(url("${self}/modules/tools/wlogout/icons/${dir}/logout.png"));
            }

            #suspend {
                background-image: image(url("${self}/modules/tools/wlogout/icons/${dir}/suspend.png"));
            }

            #hibernate {
                background-image: image(url("${self}/modules/tools/wlogout/icons/${dir}/hibernate.png"));
            }

            #shutdown {
                background-image: image(url("${self}/modules/tools/wlogout/icons/${dir}/shutdown.png"));
            }

            #reboot {
                background-image: image(url("${self}/modules/tools/wlogout/icons/${dir}/reboot.png"));
            }
          '';
      };
    }) users;
  };
}
