{ config, lib, ... }:
let
  users = config.dro1dSystems.system.users.users;
in
{
  # hooks are a part of home-manager's git config so everything in here should be wrapped
  home-manager.users = lib.mapAttrs (_username: _u: {
    imports = [
      ./flake-lock-prepare-commit-msg.nix
    ];
  }) users;
}
