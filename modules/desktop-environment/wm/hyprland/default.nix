{
  imports = [
    ./hyprland.nix

    ./hyprdynamicmonitors.nix
    ./hyprlock.nix
    ./hypridle.nix
    ./hyprsunset.nix
    ./hyprpaper.nix
  ];

  options.dro1dSystems.desktop.wm = {};
}
