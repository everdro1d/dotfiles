{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    types
    mkOption
    mapAttrs
    mkEnableOption
    ;

  cfg = config.dro1dSystems.tools.kitty;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.tools.kitty = {
    enable = mkEnableOption "Enable kitty.";

    themeFile = mkOption {
      type = types.str;
      default = config.nix-styles.themes.${config.nix-styles.activeTheme}.kittyThemeFile;
      defaultText = lib.literalExpression "config.nix-styles.themes.\${config.nix-styles.activeTheme}.kittyThemeFile";
      description = "Name of the built-in theme file that kitty should use.";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      kitty
      kitty-themes
    ];

    home-manager.users = mapAttrs (_username: _u: {
      programs.kitty = {
        enable = true;
        font = {
          name = config.dro1dSystems.desktop.fonts.terminal.name;
          size = config.dro1dSystems.desktop.fonts.terminal.size;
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
