{ ... }:
{
  imports = [
    ./bootloader

    ./home-manager.nix
    ./nix.nix

    ./shells.nix
    ./users.nix
    ./services.nix

    ./home-setup.nix
    ./misc.nix
  ];

  options.dro1dSystems = {
    home = {};
    users = {};
  };
}
