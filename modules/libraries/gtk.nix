{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkOption mkEnableOption mapAttrs types;
  inherit (config) nix-styles;

  cfg = config.dro1dSystems.libraries.gtk;
  con = config.dro1dSystems;
  users = config.dro1dSystems.users.users;
in
{
  options.dro1dSystems.libraries.gtk = {
    enable = mkEnableOption "Enable gtk.";

    theme = {
      package = lib.mkOption {
        type = lib.types.package;
        description = "Package providing the GTK theme.";
      };

      name = lib.mkOption {
        type = lib.types.str;
        description = "Name of the GTK theme.";
      };
    };

    iconTheme = {
      package = lib.mkOption {
        type = lib.types.package;
        description = "Package providing the icon theme.";
      };

      name = lib.mkOption {
        type = lib.types.str;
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

        colorScheme = if (nix-styles.isDark) then "dark" else "light";

        cursorTheme = {
          package = con.desktop.setup.pointerCursor.package;
          name = con.desktop.setup.pointerCursor.name;
          size = con.desktop.setup.pointerCursor.size;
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
