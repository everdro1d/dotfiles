{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mapAttrs mkEnableOption;
  cfg = config.dro1dSystems.tools.btop;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.tools.btop.enable = mkEnableOption "Enable btop.";

  config = mkIf cfg.enable {
    environment = {
      systemPackages = with pkgs; [
        btop
      ];
    };

    home-manager.users = mapAttrs (_username: _u: {
      programs.btop = {
        enable = true;
        settings = {
          color_theme = config.nix-styles.activeTheme;
        };
      };
    }) users;
  };
}
