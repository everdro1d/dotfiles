{ pkgs, ... }:
{
  dro1dSystems = {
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
      defaultEntry = 2;

      theme = {
        enable = true;
        name = "mornye";
        gfxScreenSize = "1920x1200,auto";
        resolution = "1920x1200";
      };
    };

    services = {
    };

  };

# --- PKGS ---
  environment.systemPackages = with pkgs; [
    jq

    prismlauncher # mc launcher

    spotify
    proton-vpn
    synology-drive-client
  ];

# --- MISC ---
  time.timeZone = "CET";

  i18n.defaultLocale = "en_CA.UTF-8";

  system.stateVersion = "25.05";

  imports = [
    ./waybar-settings.nix
  ];
}
