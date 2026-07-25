{ config, lib, ... }:
let
  inherit (lib) mkIf mkOption mkEnableOption mapAttrs types;

  cfg = config.dro1dSystems.desktop.setup;
  users = config.dro1dSystems.users.users;
in
{
  options.dro1dSystems.desktop.setup = {
    enable = mkEnableOption "Enable desktop setup.";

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
    environment.systemPackages = [ ]
    ++ lib.optional cfg.pointerCursor.enable cfg.pointerCursor.package
    ;

    home-manager.users = mapAttrs (username: u: {
      home.pointerCursor = mkIf cfg.pointerCursor.enable {
        name = cfg.pointerCursor.name; #"Vimix-cursors";
        size = cfg.pointerCursor.size; #20;
        package = cfg.pointerCursor.package; #pkgs.vimix-cursors;
      };
    }) users;
  };
}
