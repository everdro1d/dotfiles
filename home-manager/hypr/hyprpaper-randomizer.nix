{ inputs, pkgs, ... }:
{
  home.packages = [ inputs.hyprpaper-randomizer.packages.${pkgs.stdenv.hostPlatform.system}.default ];
}
