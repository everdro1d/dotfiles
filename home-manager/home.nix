{ config, pkgs, inputs, ... }:
{
  home = {
    stateVersion = "25.05";

    packages =  [
      inputs.hyprdynamicmonitors.packages.${pkgs.system}.default
      inputs.gazelle.packages.${pkgs.system}.default
    ];
  };

  imports = [
    ./home-programs.nix
    ./home-directory/home-setup.nix

    ./waybar.nix
    ./hypr/hypr.nix
    ./hypr/hyprdynamicmonitors.nix
    ./hypr/hyprlock.nix
    ./hypr/hypridle.nix

    ./apps/waybar.nix
    ./apps/anyrun.nix

    ./utils/git.nix
    ./utils/btop.nix
    ./utils/wlogout.nix
  ];

  home.file.".config/hypr/hyprpaper.conf".source = ./raw/hypr/hyprpaper.conf;
  home.file.".vpvrc".source = ./raw/apps/vpv-config;
  home.file.".vitetris".source = ./raw/apps/.vitetris;

  gtk = {
    enable = true;

    colorScheme = "dark";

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
  };
}
