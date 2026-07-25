{ config, lib, ... }:
let
  inherit (lib) mkIf mkOption mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.profiles.defaults;
  users = config.dro1dSystems.users.users;
in
{
  options.dro1dSystems.profiles.defaults = mkOption {
    enable = mkEnableOption "Enable the default profile (sets default options without default profiles).";
  };

  config = mkIf cfg.enable {
    dro1dSystems = {
      home.setup.enable = true; # create and link default dirs

      shells.enable = true;

      applications = {
        qimgv.enable = true;
        qutebrowser.enable = true;
        proton-pass = {
          enable = true;
          cli.enable = true;
        };
      };

      tools = {
        clipse.enable = true;
        fzf.enable = true;
        bat.enable = true;

        kitty = true;
      };

      packages = {
        vlc.enable = true;
      };

      services = {
        tailscale.enable = true;
        ssh.enable = true;

        mounting.enable = true;
      };

      hardware = {
        bluetooth.enable = true;
        powerManagement = mkIf config.dro1dSystems.isPortable {
          enable = true;
          notify = true;
          chargingLimit = true;
        };
      };

      users.users = mapAttrs (username: u: {
        extraGroups = [ "render" "input" "audio" "video" ];
      }) users;
    };
  };
}
