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
    };

    bootloader.grub.enable = true;

    # replace these with profiles later (mostly)
    applications = {
      neovim.enable = true;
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

  system.stateVersion = "26.05";
}
