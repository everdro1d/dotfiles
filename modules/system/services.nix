{ config, lib, ... }:
let
  inherit (lib)
    types
    mkOption
    concatLists
    mapAttrsToList
    mapAttrs
    listToAttrs
    unique
    ;
  cfg = config.dro1dSystems.system.users;
in
{
  options.dro1dSystems.system.users.services = mkOption {
    type =
      with types;
      attrsOf (
        submodule (
          { name, ... }: {
            options = {

              description = mkOption {
                type = types.str;
                default = name;
                description = "A description of the user (purpose, etc.).";
              };

              group = mkOption {
                type = types.str;
                description = "Primary group for the service user. Must not be 'users'.";
              };

            };
          }
        )
      );
    default = { };
    description = "Service users.";
  };

  config = {
    assertions = concatLists (
      mapAttrsToList (username: s: [
        {
          assertion = s.group != "users";
          message = "Service account '${username}' cannot have 'users' as its primary group.";
        }
      ]) cfg.services
    );

    users.groups =
      let
        names = unique (mapAttrsToList (_name: s: s.group) cfg.services);
        groups = map (name: {
          name = name;
          value = { };
        }) names;
      in
      listToAttrs groups;

    users.users = mapAttrs (_username: s: {
      isNormalUser = false;
      isSystemUser = true;

      description = s.description;

      group = s.group;
    }) cfg.services;
  };
}
