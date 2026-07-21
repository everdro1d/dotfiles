{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkOption mkEnableOption mapAttrs types;

  cfg = config.dro1dSystems.libraries.java;
  users = config.dro1dSystems.users.users;
in
{
  options.dro1dSystems.libraries.java = {
    enable = mkEnableOption "";

    jdkPackage = mkOption {
      type = types.bool;
      default = false;
      description = "";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
    ];

    programs.java = { # setup jdk path to /run/current-system/sw/lib/openjdk
      enable = true;
      package = pkgs.jdk21;
    };

    home-manager.users = mapAttrs (username: u: {

    }) users;
  };
}
