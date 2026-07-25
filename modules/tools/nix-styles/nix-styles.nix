{ self, inputs, config, lib, pkgs, ... }:
let
  inherit (lib) mkOption types mapAttrs;
  cfg = config.dro1dSystems.nix-styles;
  users = config.dro1dSystems.users.users;


  darkFileContent = lib.strings.trim (builtins.readFile (self + /.is-dark));

  theme-switch = pkgs.writeScriptBin "theme-switch" (builtins.readFile (self + /utils/theme-switch));

  mkColorFileContent = format:
    lib.concatStringsSep "\n"
      (lib.mapAttrsToList
        (key: value: ''${key}: "${value}"'')
        config.nix-styles.colors.${format})
    + "\n";

  themesFileContent =
    ''active: "${config.nix-styles.activeTheme}"'' + "\n" +
    ''light: "${config.nix-styles.lightTheme}"'' + "\n" +
    ''dark: "${config.nix-styles.darkTheme}"'' + "\n";

  colorFiles =
    lib.genAttrs [ "hex" "rgb" "hsl"] (format: pkgs.writeText format (mkColorFileContent format));
in
{
  options.dro1dSystems.nix-styles = mkOption {
    type = types.submodule ({ ... }: {
      options = {

        lightTheme = mkOption {
          type = types.str;
          default = "kanagawa-lotus";
        };

        darkTheme = mkOption {
          type = types.str;
          default = "kanagawa-wave";
        };

      };
    });
    default = {};
    description = "Setup nix-styles.";
  };

  imports = [
    inputs.nix-styles.nixosModules.default

    ./themes
  ];

  config = {

    nix-styles = {
      enable = true;

      isDark = (darkFileContent == "dark");

      lightTheme = cfg.lightTheme;
      darkTheme  = cfg.darkTheme;

      strictColors = true;
    };

    home-manager = {
      sharedModules = [
        inputs.nix-styles.homeModules.default
      ];

      users = mapAttrs (username: u: {
        home = {
          packages = [
            theme-switch
          ];

          file = {
            ".local/state/nix-styles/is-dark".source = pkgs.writeText "is-dark" darkFileContent;
            ".local/state/nix-styles/themes".source = pkgs.writeText "themes" themesFileContent;
          } // (lib.mapAttrs' (format: derivation:
            lib.nameValuePair ".local/state/nix-styles/${format}" { source = derivation; }
          ) colorFiles);
        };

      }) users;
    };
  };
}
