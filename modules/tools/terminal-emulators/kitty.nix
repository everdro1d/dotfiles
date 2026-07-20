{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf types mkOption mapAttrs mkEnableOption;

  cfg = config.dro1dSystems.tools.kitty;
  users = config.dro1dSystems.users.users;
in
{
  options.dro1dSystems.tools.kitty = mkOption {
    type = types.submodule ({ ... }: {
      options = {
        enable = mkEnableOption "Enable kitty.";

        themeFile = mkOption {
          type = types.str;
          default = if (config.nix-styles.isDark) then
            "kanagawa" else "kanagawa_light";
        };
      };
    });
    default = {};
    description = "Configure kitty.";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      kitty
      kitty-themes
    ];

    home-manager.users = mapAttrs (username: u: {
      programs.kitty = {
        enable = true;
        font = {
          name = config.dro1dSystems.fonts.terminal.name;
          size = config.dro1dSystems.fonts.terminal.size;
        };

        themeFile = cfg.themeFile;

        settings = {
          cursor_blink_interval = 0;
          confirm_os_window_close = 0;
          background_opacity = "1";
        };
      };
    }) users;
  };
}
