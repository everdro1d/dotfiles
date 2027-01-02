{ ... }:
{
  imports = [
    ./bluetooth.nix
    ./nvidia.nix
    ./powerManagement.nix
    ./tablet.nix
  ];

  options.dro1dSystems.hardware = { };
}
