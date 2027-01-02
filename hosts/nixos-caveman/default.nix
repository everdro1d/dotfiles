{
  inputs,
  config,
  pkgs,
  ...
}:
let
  inherit (inputs.nix-secrets.private) identity;
  inherit (config.security.nix-secrets) secrets;
in
{
  dro1dSystems = {

    profiles = {
      defaults.enable = true;
      dev.enable = true;

      hyprland.enable = true;

      monitoring.enable = true;

      games.enable = true;
    };

    desktop.loginManagers.backend = "tuigreet";

    system = {
      isPortable = true;

      users.users = {
        ${identity.online.username} = {
          identity = {
            name = identity.online.fullName;
            email = identity.online.email;
            pubKeys = identity.online.pubKeys;
          };
          trusted = true;
          hashedPasswordFile = secrets."users/${identity.online.username}/password".path;
        };

        ${identity.personal.username} = {
          identity = {
            name = identity.personal.fullName;
            email = identity.personal.email;
            pubKeys = identity.personal.pubKeys;
          };
          hashedPasswordFile = secrets."users/${identity.personal.username}/password".path;
        };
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

    services = {
      hyprsunset.profile = [
        {
          time = "09:00";
          temperature = 6000;
        }
        {
          time = "17:00";
          temperature = 3000;
        }
      ];
    };
  };

  # --- PKGS ---
  environment.systemPackages = with pkgs; [
    yt-dlp

    spotify
  ];

  # --- MISC ---
  time.timeZone = "America/Edmonton";

  i18n.defaultLocale = "en_CA.UTF-8";

  system.stateVersion = "25.05";

  imports = [
    ./waybar-settings.nix
  ];
}
