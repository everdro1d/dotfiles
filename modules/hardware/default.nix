{ ... }:
{
  imports = [
    ./nvidia.nix
    ./tablet.nix
  ];

  options.dro1dSystems.hardware = {};
}
