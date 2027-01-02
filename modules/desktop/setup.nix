{ config, lib, ... }:
let
  inherit (lib)
    mkIf
    mkOption
    mkEnableOption
    mapAttrs
    types
    ;

  cfg = config.dro1dSystems.desktop.setup;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.desktop.setup = {
    enable = mkEnableOption "Enable desktop setup.";

    transparency.enable = mkEnableOption "enable transparency (opacity settings)";

    pointerCursor = {
      enable = mkEnableOption "Enable pointer-cursor.";

      package = mkOption {
        type = types.package;
        description = "Pointer-cursor package.";
      };

      size = mkOption {
        type = types.int;
        description = "Size of pointer-cursor.";
      };

      name = mkOption {
        type = types.str;
        description = "Name of pointer-cursor in provided package.";
      };
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = lib.optional cfg.pointerCursor.enable cfg.pointerCursor.package;

    home-manager.users = mapAttrs (_username: _u: {
      home.pointerCursor = mkIf cfg.pointerCursor.enable {
        enable = true;
        name    = cfg.pointerCursor.name;    # "Vimix-cursors";
        size    = cfg.pointerCursor.size;    # 20;
        package = cfg.pointerCursor.package; # pkgs.vimix-cursors;

        hyprcursor.enable = true;
        gtk.enable = true;
        x11.enable = true;
      };
    }) users;
  };
}
