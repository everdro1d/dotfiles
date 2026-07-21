{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkOption mkEnableOption mapAttrs types;

  cfg = config.dro1dSystems.libraries.gtk;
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

    home-manager.users = mapAttrs (username: u: {
      gtk = {
        enable = true;

        colorScheme = if (config.nix-styles.isDark) then "dark" else "light";

        cursorTheme = {
          package = config.home.pointerCursor.package;
          name = config.home.pointerCursor.name;
          size = config.home.pointerCursor.size;
        };

        theme = {
          package = cfg.theme.package; #pkgs.kanagawa-gtk-theme;
          name = cfg.theme.name; #"Kanagawa-B";
        };

        iconTheme = {
          package = cfg.iconTheme.package; #pkgs.kanagawa-icon-theme;
          name = cfg.iconTheme.name; #"oomox-Kanagawa";
        };

        font = {
          name = config.dro1dSystems.fonts.default.name;
          size = config.dro1dSystems.fonts.default.size;
        };

        gtk4.theme = config.gtk.theme;
      };

    }) users;
  };
}
