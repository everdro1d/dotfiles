{ lib, ... }:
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

    system.isPortable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether the current system device is portable (enables power mgmt, etc.).";
    };
  };
}
