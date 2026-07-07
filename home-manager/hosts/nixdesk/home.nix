{ pkgs, config, ... }:
{
  home.stateVersion = "26.05";

  home.shell.enableBashIntegration = true;

  imports = [
    ./home-programs.nix
    ./home-packages.nix
    ./home-files.nix

    ../../home-directory/home-setup.nix

    ../../hypr
    ../../apps/waybar.nix
    ./waybar-settings.nix
    ../../apps/anyrun.nix
    ../../apps/qutebrowser.nix
    ../../apps/notify-history-tui.nix
    ../../apps/gazelle.nix
    ../../apps/xplr/xplr-picker.nix # use as default file picker application

    ./systemd.nix
    ../../utils/mako.nix
    ../../utils/wlogout.nix
    ../../utils/kitty.nix
  ];

  # sets a default for those that dont follow gtk theme
  home.pointerCursor = {
    name = "Vimix-cursors";
    size = 20;
    package = pkgs.vimix-cursors;
  };

  gtk = {
    enable = true;

    colorScheme = "dark";

    cursorTheme = {
      package = pkgs.vimix-cursors;
      name = "Vimix-cursors";
      size = 20;
    };

    theme = {
      package = pkgs.kanagawa-gtk-theme;
      name = "Kanagawa-B";
    };

    iconTheme = {
      package = pkgs.kanagawa-icon-theme;
      name = "oomox-Kanagawa";
    };

    font = {
      name = "JetBrains Mono Nerd Font";
      size = 12;
    };

    gtk4.theme = config.gtk.theme;
  };
}
