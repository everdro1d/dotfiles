{
  home = {
    stateVersion = "25.05";
  };

  imports = [
    ./home-programs.nix

    ./hypr.nix
    ./waybar.nix
    ./kanshi.nix

    ./git.nix
  ];

  gtk = {
    enable = true;

    colorScheme = "dark";

    font = {
      name = "JetBrains Mono Nerd Font";
      size = 12;
    };
  };

}
