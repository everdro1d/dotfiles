{ config, inputs, pkgs, ... }:
{
  home.packages = [ inputs.gazelle.packages.${pkgs.stdenv.hostPlatform.system}.default ];

  programs.gazelle = {
    enable = true;

    settings = {
      theme = if (config.nix-styles.isDark) then "catppuccin-mocha" else "atom-one-light";
    };
  };
}
