{ config, lib, ... }:
let
  inherit (lib) types mkOption mkIf mapAttrs optionals;
  cfg = config.dro1dSystems.users;
in
{
  options.dro1dSystems.users = {
    defaults = {
      extraGroups = mkOption {
        type = types.listOf types.singleLineStr;
        default = [];
      };
    };

    users = mkOption {
      type = types.attrsOf (types.submodule ({ name, ... }: {
        options = {
          autoLogin = mkOption {
            type = types.bool;
            default = false;
          };

          allowRemoteLogin = mkOption {
            type = types.bool;
            default = false;
          };

          loginKeys = mkOption {
            type = types.listOf types.singleLineStr;
            default = [];
          };

          trusted = mkOption {
            type = types.bool;
            default = false;
          };

          description = mkOption {
            type = types.str;
            default = name;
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
  };

  config = let
    autoLoginUser = lib.findFirst (u: cfg.users.${u}.autoLogin) null (lib.attrNames cfg.users);
  in {
    assertions = [
      {
        assertion = (lib.count (u: u.autoLogin) (lib.attrValues cfg.users)) <= 1;
        message = "Error: at most one user can have 'autoLogin' set to true";
      }
    ];

    services.getty.autologinUser = mkIf (autoLoginUser != null) autoLoginUser;

    users.users = mapAttrs (username: u: {
      isNormalUser = true;

      description = u.description;

      extraGroups =
        []
        ++ (optionals u.trusted [ "wheel" "networkmanager" ])
        ++ u.extraGroups
        ++ cfg.defaults.extraGroups;

      openssh.authorizedKeys.keys = mkIf u.allowRemoteLogin u.loginKeys;

    }) cfg.users;
  };
}
