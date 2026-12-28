{ config, lib, ... }:
let
  inherit (lib) mkIf mkOption mkEnableOption mapAttrs types;
  inherit (config) nix-styles;

  cfg = config.dro1dSystems.libraries.gtk;
  con = config.dro1dSystems.desktop;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.libraries.gtk = {
    enable = mkEnableOption "Enable gtk.";

    theme = {
      package = mkOption {
        type = types.package;
        description = "Package providing the GTK theme.";
      };

      name = mkOption {
        type = types.str;
        description = "Name of the GTK theme.";
      };
    };

    iconTheme = {
      package = mkOption {
        type = types.package;
        description = "Package providing the icon theme.";
      };

      name = mkOption {
        type = types.str;
        description = "Name of the icon theme.";
      };
    };

    enableXDGPortal = mkOption {
      type = types.bool;
      default = false;
      description = "Enable the xdg-desktop-portal-gtk";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [
      cfg.theme.package
      cfg.iconTheme.package
    ];

    xdg.portal = lib.optionalAttrs cfg.enableXDGPortal {
      enable = true;

      config.common = {
        default = [ "gtk" ];
      };
    };

    home-manager.users = mapAttrs (username: u: { config, ... }: {
      gtk = {
        enable = true;

        # treated as manual override - caused problems on some themes
        # colorScheme = if (nix-styles.isDark) then "dark" else "light";

        cursorTheme = {
          package = con.setup.pointerCursor.package;
          name = con.setup.pointerCursor.name;
          size = con.setup.pointerCursor.size;
        };

        theme = {
          package = cfg.theme.package;
          name = cfg.theme.name;
        };

        iconTheme = {
          package = cfg.iconTheme.package;
          name = cfg.iconTheme.name;
        };

        font = {
          name = con.fonts.default.name;
          size = con.fonts.default.size;
        };

        gtk4.theme = config.gtk.theme;
      };

    }) users;
  };
}
