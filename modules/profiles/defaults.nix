{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.profiles.defaults;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.profiles.defaults.enable = mkEnableOption "Enable the default profile (sets default options without default profiles).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      home.setup.enable = true; # create and link default dirs

      system.shells.enable = true;

      applications = {
        qimgv.enable = true;
        qutebrowser.enable = true;
        localsend.enable = true;
        proton-pass = {
          enable = true;
          cli.enable = true;
        };
        synology-drive.enable = true;
      };

      tools = {
        clipse.enable = true;
        fzf.enable = true;
        bat.enable = true;
        zoxide.enable = true;

        kitty.enable = true;
      };

      packages = {
        vlc.enable = true;
      };

      desktop.fonts.extraFontPackages = with pkgs; [
        corefonts
      ];

      services = {
        tailscale.enable = true;
        ssh.enable = true;
        proton-vpn = {
          enable = true;
          gui.enable = true;
        };

        mounting.enable = true;
      };

      hardware = {
        bluetooth.enable = true;
        powerManagement = mkIf config.dro1dSystems.system.isPortable {
          enable = true;
          notify = true;
          chargingLimit = true;
        };
      };

      system.users.defaults.extraGroups = [ "render" "input" "audio" "video" ];
    };
  };
}
