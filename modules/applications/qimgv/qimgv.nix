{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.applications.qimgv;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.applications.qimgv.enable = mkEnableOption "Enable and setup qimgv";

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      qimgv
    ];

    xdg.mime.defaultApplications = {
      "image/*" = "qimgv.desktop";
    };

    home-manager.users = mapAttrs (username: u: {
      home.file = let
        inherit (config.nix-styles) colors;
      in {
        ".config/qimgv/qimgv.conf".source = ./qimgv.conf;
        ".config/qimgv/theme.conf".source = pkgs.replaceVars ./theme.conf {
          foreground = colors.hex.foreground;
          background = colors.hex.background;
          inactive-tab-background = colors.hex.inactive-tab-background;
          color8 = colors.hex.color8;
          color13 = colors.hex.color13;
        };
      };
    }) users;
  };
}
