{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mapAttrs mkEnableOption;
  cfg = config.dro1dSystems.tools.bat;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.tools.bat.enable = mkEnableOption "Enable bat.";

  config = mkIf cfg.enable {
    environment = {
      systemPackages = with pkgs; [
        bat
      ];
    };

    home-manager.users = mapAttrs (_username: _u: {
      programs.bat = {
        enable = true;
        config = {
          theme = "ansi";
          color = "always";
          style = "numbers";
        };
      };
    }) users;
  };
}
