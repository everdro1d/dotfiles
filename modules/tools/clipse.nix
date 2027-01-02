{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.dro1dSystems.tools.clipse;
in
{
  options.dro1dSystems.tools.clipse.enable = mkEnableOption "Enable clipse.";

  config = mkIf cfg.enable {
    environment = {
      systemPackages = with pkgs; [
        clipse
      ];

      shellAliases = {
        "cl" = "clipse -a";
      };
    };
  };
}
