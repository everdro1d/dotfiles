{
  imports = [
    ./nixos-configuration.nix
    ./packages.nix
    ./programs.nix
    ./security.nix
    ./services.nix

    ./nvidia.nix
    ./tablet.nix
  ];
}
