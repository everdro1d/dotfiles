{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.services.gnome-keyring;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.services.gnome-keyring = {
    enable = mkEnableOption "Enable the gnome-keyring";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      libsecret
    ];

    security.pam.services = {
      login.enableGnomeKeyring = true;
      hyprlock.enableGnomeKeyring = mkIf config.dro1dSystems.tools.hyprlock.enable true;
    };
    services.gnome = {
      gnome-keyring.enable = true;
      gcr-ssh-agent.enable = false;
    };

    home-manager.users = mapAttrs (_username: _u: {
    }) users;
  };
}
