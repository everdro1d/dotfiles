{ config, lib, pkgs, ... }:
let
  inherit (lib) optional mkEnableOption;
  cfg = config.dro1dSystems.packages;
in
{
  options.dro1dSystems.packages = {
    htop.enable = mkEnableOption "Enable htop.";
  };

  config = {
    environment.systemPackages = builtins.concatLists [
      (optional cfg.htop.enable pkgs.htop)
    ];
  };
}
