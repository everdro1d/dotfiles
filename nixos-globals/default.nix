{
  imports = [
    ./modules/utils/tailscale.nix

    ./nixos-configuration.nix
    ./nixos-packages.nix
    ./nixos-programs.nix
    ./nixos-security.nix
    ./nixos-services.nix
  ];
}
