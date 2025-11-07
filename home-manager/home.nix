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

    ./hypr.nix
    ./waybar.nix
    ./hyprdynamicmonitors.nix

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
