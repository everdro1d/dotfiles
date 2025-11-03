{
  home = {
    stateVersion = "25.05";
  };

  imports = [
    ./home-programs.nix

    ./hypr.nix
    ./waybar.nix

    ./git.nix
  ];
}
