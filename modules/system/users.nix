{ config, lib, ... }:
let
  inherit (lib) types mkOption mapAttrs optionals;
  cfg = config.dro1dSystems.users;
in
{
  options.dro1dSystems.users.users = mkOption {
    type = types.attrsOf (types.submodule ({ name, ... }: {
      options = {

        trusted = mkOption {
          type = types.bool;
          default = false;
        };

        description = mkOption {
          type = types.str;
          default = "${name}";
        };

        extraGroups = mkOption {
          type = types.listOf types.singleLineStr;
          default = [];
        };

        identity = mkOption {
          type = types.submodule ({ ... }: {
            options = {

              username = mkOption {
                type = types.str;
                default = name;
                description = "User identity name (used for: git, etc.).";
              };

              email = mkOption {
                type = types.str;
                description = "User identity email (used for: git, etc.).";
              };

              keys = mkOption {
                type = types.listOf types.singleLineStr;
                default = [];
                description = "Public keys to add to the user's authorized keys file.";
              };
            };
          });
          default = {};
        };
      };
    }));

    default = {};
    description = "Standard users and profiles.";
  };

  config = {
    users.users = mapAttrs (username: u: {
        isNormalUser = true;
        isSystemUser = false;

        description = u.description;

        group = "users";

        extraGroups =
          []
          ++ (optionals u.trusted [ "wheel" "networkmanager" ])
          ++ u.extraGroups;

        openssh.authorizedKeys.keys = u.identity.keys;

    }) cfg.users;
  };
}
