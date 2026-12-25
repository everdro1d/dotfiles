{ self, inputs, config, lib, pkgs, ... }:
let
  inherit (lib) mkOption types mapAttrs;
  inherit (config.nix-styles) colors;

  cfg = config.dro1dSystems.desktop.nix-styles;
  users = config.dro1dSystems.system.users.users;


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
  options.dro1dSystems.desktop.nix-styles = mkOption {
    type = types.submodule ({ ... }: {
      options = {

        lightTheme = mkOption {
          type = types.str;
          default = "kanagawa-lotus";
          # these might actually go off the attribute names
          description = "The name of the light theme file nix-styles should apply.";
        };

        darkTheme = mkOption {
          type = types.str;
          default = "kanagawa-wave";
          description = "The name of the dark theme file nix-styles should apply.";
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

    console.colors = map (lib.removePrefix "#") [
      colors.hex.background # 0: default background color
      colors.hex.color1     # 1: red
      colors.hex.color2     # 2: green
      colors.hex.color3     # 3: yellow
      colors.hex.color4     # 4: blue
      colors.hex.color5     # 5: magenta
      colors.hex.color6     # 6: cyan
      colors.hex.foreground # 7: default text color
      colors.hex.color8     # 8: brightblack
      colors.hex.color9     # 9: brightred
      colors.hex.color10    # 10: brightgreen
      colors.hex.color11    # 11: brightyellow
      colors.hex.color12    # 12: brightblue
      colors.hex.color13    # 13: brightmagenta
      colors.hex.color14    # 14: brightcyan
      colors.hex.color15    # 15: brightwhite
    ];
  };
}
