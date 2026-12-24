{ config, lib, pkgs, ... }:
let
  inherit (lib) mapAttrs;
  users = config.dro1dSystems.system.users.users;
in
{
  environment.systemPackages = with pkgs; [
    home-manager
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";

    users = mapAttrs (username: u: {
      home.stateVersion = config.system.stateVersion;
    }) users;
  };
}
