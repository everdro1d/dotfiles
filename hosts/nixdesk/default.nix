{ pkgs, ... }:
{
  dro1dSystems = {

    desktop.setup = {
      pointerCursor = {
        package = pkgs.vimix-cursors;
        name = "Vimix-cursors";
        size = 20;
      };
    };

    users.users.everdro1d = {
      identity.email = "everdro1d-github@pm.me";
      trusted = true;
      extraGroups = [ "render" "input" "audio" "video" ];
    };

    bootloader.grub = {
      enable = true;
      defaultEntry = 2;

      theme = {
        enable = true;
        name = "younuo";
        gfxScreenSize = "1920x1080,auto";
        resolution = "1080p";
      };
    };

    hardware = {
      nvidia.enable = true;
      tablet.enable = true;
    };

    # replace these with profiles later (mostly)
    applications = {
      neovim.enable = true;
      waybar.enable = true;
    };

    tools = {
      tmux.enable = true;
      git.enable = true;

      fzf.enable = true;
      bat.enable = true;

      bandwhich.enable = true;
    };

    packages = {
      htop.enable = true;
    };

    services = {
      tailscale.enable = true;
      ssh.enable = true;

      mounting = {
        enable = true;
        tui.enable = true;
      };
    };

    shells.enable = true;

  };

# --- PKGS ---
  environment.systemPackages = with pkgs; [
    jq

    prismlauncher # mc launcher

    yt-dlp

    spotify
    proton-vpn
    synology-drive-client
  ];

# --- MISC ---
  time.timeZone = "America/Edmonton";

  i18n.defaultLocale = "en_CA.UTF-8";

  system.stateVersion = "26.05";

  imports = [
    ./waybar-settings.nix
  ];
}
