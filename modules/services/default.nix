{
  imports = [
    ./gnome-keyring.nix
    ./hypridle.nix
    ./hyprpaper.nix
    ./hyprsunset.nix
    ./mako.nix
    ./mounting.nix
    ./proton-vpn.nix
    ./ssh.nix
    ./tailscale.nix
  ];

  options.dro1dSystems.services = { };
}
