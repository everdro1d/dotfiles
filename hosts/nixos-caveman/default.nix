{ pkgs, ... }:
{
  dro1dSystems = {
    isPortable = true;

    profiles = {
      defaults.enable = true;
      dev.enable = true;

      hyprland.enable = true;

      monitoring.enable = true;

      games.enable = true;
    };

    users.users.everdro1d = {
      identity.email = "everdro1d-github@pm.me";
      trusted = true;
    };

    bootloader.grub = {
      enable = true;
      useOSProber = true;
      defaultEntry = 2;

      theme = {
        enable = true;
        name = "mornye";
        gfxScreenSize = "1920x1200,auto";
        resolution = "1920x1200";
      };
    };

  };

# --- PKGS ---
  environment.systemPackages = with pkgs; [
    jq

    spotify
  ];

# --- MISC ---
  time.timeZone = "CET";

  i18n.defaultLocale = "en_CA.UTF-8";

  system.stateVersion = "25.05";

  imports = [
    ./waybar-settings.nix
  ];
}
