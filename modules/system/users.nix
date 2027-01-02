{ config, lib, ... }:
let
  inherit (lib)
    types
    mkOption
    mkIf
    mapAttrs
    optionals
    ;
  cfg = config.dro1dSystems.system.users;
in
{
  options.dro1dSystems.system.users = {
    defaults = {
      extraGroups = mkOption {
        type = with types; listOf singleLineStr;
        default = [ ];
        example = [
          "audio"
          "video"
          "input"
          "render"
        ];
        description = "Extra groups all users should be added to.";
      };
    };

    root = {
      allowRemoteLogin = mkOption {
        type = types.bool;
        default = false;
        description = "Allow ssh login for the root user.";
      };

      loginKeys = mkOption {
        type = with types; listOf singleLineStr;
        default = [ ];
        description = "Public keys to add to the root user authorized keys file.";
      };
    };

    users = mkOption {
      type = types.attrsOf (
        types.submodule (
          { name, ... }: {
            options = {
              autoLogin = mkOption {
                type = types.bool;
                default = false;
                description = "Whether to autologin this user. NOTE! Only one user can have this set.";
              };

              allowRemoteLogin = mkOption {
                type = types.bool;
                default = false;
                description = "Allow ssh logins to this user.";
              };

              loginKeys = mkOption {
                type = with types; listOf singleLineStr;
                default = [ ];
                description = "Public keys to add to the user's authorized keys file.";
              };

              trusted = mkOption {
                type = types.bool;
                default = false;
                description = "Administrator Rights - ex: groups wheel and networkmanager";
              };

              description = mkOption {
                type = types.str;
                default = name;
                description = "Description of the user and additional context.";
              };

              extraGroups = mkOption {
                type = with types; listOf singleLineStr;
                default = [ ];
                description = "A list of extra groups the user should be added to.";
              };

              identity = mkOption {
                type = types.submodule {
                  options = {
                    name = mkOption {
                      type = types.str;
                      default = name;
                      description = "User identity name (used for: git, etc.).";
                    };

                    email = mkOption {
                      type = types.str;
                      description = "User identity email (used for: git, etc.).";
                    };

                    pubKeys = mkOption {
                      type = with types; listOf singleLineStr;
                      default = [ ];
                      description = "Public keys to add to the user's allowed_signers file or other outgoing connections.";
                    };
                  };
                };
                default = { };
                description = "User's identity settings (used for: git, etc.).";
              };

              hashedPasswordFile = mkOption {
                type = with types; nullOr str;
                default = null;
                description = ''
                  The file should contain exactly one line, the salted password hash
                  produced by `mkpasswd`. Use `:set binary noeol` in nvim.
                '';
              };

            };
          }
        )
      );
      default = { };
      description = "Standard users and profiles.";
    };
  };

  config = {
    assertions = [
      {
        assertion = (lib.count (u: u.autoLogin) (lib.attrValues cfg.users)) <= 1;
        message = "Error: at most one user can have 'autoLogin' set to true";
      }
    ];

    dro1dSystems.desktop.loginManagers.autoLogin =
      let
        autoLoginUser = lib.findFirst (u: cfg.users.${u}.autoLogin) null (lib.attrNames cfg.users);
      in
      mkIf (autoLoginUser != null) {
        enable = true;
        user = autoLoginUser;
      };

    users = {
      mutableUsers = false;

      users = {
        root = {
          openssh.authorizedKeys.keys = mkIf cfg.root.allowRemoteLogin cfg.root.loginKeys;

          hashedPasswordFile = config.security.nix-secrets.secrets."users/root/password".path;
        };
      }
      // mapAttrs (_username: u: {
        isNormalUser = true;

        description = u.description;

        extraGroups =
          (optionals u.trusted [
            "wheel"
            "networkmanager"
          ])
          ++ u.extraGroups
          ++ cfg.defaults.extraGroups;

        openssh.authorizedKeys.keys = mkIf u.allowRemoteLogin u.loginKeys;

        hashedPasswordFile = u.hashedPasswordFile;
      }) cfg.users;
    };
  };
}
