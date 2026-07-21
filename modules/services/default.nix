{
  imports = [
    ./gnome-keyring.nix
    ./hypridle.nix
    ./hyprpaper.nix
    ./hyprsunset.nix
    ./mako.nix
    ./mounting.nix
    ./ssh.nix
    ./tailscale.nix
  ];

  options.dro1dSystems.services = {};
}
