{ self, lib, pkgs, ... }:
let
  theme-switch = pkgs.writeScriptBin "theme-switch" (builtins.readFile (self + /utils/theme-switch));
in
{
  nix-styles = {
    enable = true;

    isDark = (lib.strings.trim (builtins.readFile ./is-dark) == "dark");

    lightTheme = "kanagawa-lotus";
    darkTheme = "kanagawa-wave";

    strictColors = true;
  };

  home.packages = [
      theme-switch
  ];
}
