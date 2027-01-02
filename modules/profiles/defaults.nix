{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption mkDefault;

  defTrue = mkDefault true;

  cfg = config.dro1dSystems.profiles.defaults;
  # users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.profiles.defaults.enable =
    mkEnableOption "Enable the default profile (sets default options without default profiles).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      home.setup.enable = defTrue; # create and link default dirs

      system.shells.enable = defTrue;

      applications = {
        artcraft.pdfcraft.enable = defTrue;
        qimgv.enable = defTrue;
        qutebrowser.enable = defTrue;
        localsend.enable = defTrue;
        proton-pass = {
          enable = defTrue;
          cli.enable = defTrue;
        };
        synology-drive.enable = defTrue;
      };

      tools = {
        clipse.enable = defTrue;
        fzf.enable = defTrue;
        bat.enable = defTrue;
        zoxide.enable = defTrue;

        kitty.enable = defTrue;
      };

      packages = {
        vlc.enable = defTrue;
      };

      desktop = {
        setup.transparency.enable = defTrue;
        fonts.extraFontPackages = with pkgs; [
          corefonts
        ];
      };

      services = {
        tailscale.enable = defTrue;
        ssh.enable = defTrue;
        proton-vpn = {
          enable = defTrue;
          gui.enable = defTrue;
        };

        mounting.enable = defTrue;
      };

      hardware = {
        bluetooth.enable = defTrue;
        powerManagement = mkIf config.dro1dSystems.system.isPortable {
          enable = defTrue;
          notify = defTrue;
          chargingLimit = defTrue;
        };
      };

      system.users.defaults.extraGroups = [
        "render"
        "input"
        "audio"
        "video"
      ];
    };
  };
}
