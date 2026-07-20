{ config, lib, pkgs, ... }:
let
  inherit (lib) mapAttrs;
  users = config.dro1dSystems.users.users;
in
{
  environment.systemPackages = with pkgs; [
    home-manager
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "backup";

  home-manager.users = mapAttrs (username: u: {
    home.stateVersion = config.system.stateVersion;
  }) users;
}
