{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption mkDefault;

  cfg = config.dro1dSystems.profiles.defaults;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.profiles.defaults.enable = mkEnableOption "Enable the default profile (sets default options without default profiles).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      home.setup.enable = mkDefault true; # create and link default dirs

      system.shells.enable = mkDefault true;

      applications = {
        artcraft.pdfcraft.enable = mkDefault true;
        qimgv.enable = mkDefault true;
        qutebrowser.enable = mkDefault true;
        localsend.enable = mkDefault true;
        proton-pass = {
          enable = mkDefault true;
          cli.enable = mkDefault true;
        };
        synology-drive.enable = mkDefault true;
      };

      tools = {
        clipse.enable = mkDefault true;
        fzf.enable = mkDefault true;
        bat.enable = mkDefault true;
        zoxide.enable = mkDefault true;

        kitty.enable = mkDefault true;
      };

      packages = {
        vlc.enable = mkDefault true;
      };

      desktop = {
        setup.transparency.enable = mkDefault true;
        fonts.extraFontPackages = with pkgs; [
          corefonts
        ];
      };

      services = {
        tailscale.enable = mkDefault true;
        ssh.enable = mkDefault true;
        proton-vpn = {
          enable = mkDefault true;
          gui.enable = mkDefault true;
        };

        mounting.enable = mkDefault true;
      };

      hardware = {
        bluetooth.enable = mkDefault true;
        powerManagement = mkIf config.dro1dSystems.system.isPortable {
          enable = mkDefault true;
          notify = mkDefault true;
          chargingLimit = mkDefault true;
        };
      };

      system.users.defaults.extraGroups = [ "render" "input" "audio" "video" ];
    };
  };
}
