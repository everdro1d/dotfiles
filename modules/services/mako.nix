{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkOption types mkEnableOption mapAttrs;
  inherit (config.nix-styles) colors;

  cfg = config.dro1dSystems.services.mako;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.services.mako = mkOption {
    type = types.submodule ({ ... }: {
      options = {
        enable = mkEnableOption "Enable mako.";

        anchor = mkOption {
          type = types.enum [
            "top-right"
            "top-center"
            "top-left"
            "bottom-right"
            "bottom-center"
            "bottom-left"
            "center-right"
            "center-left"
            "center"
          ];
          default = "top-right";
          description = "Where on-screen mako should display notifications.";
        };

        icons = {
          enable = mkEnableOption "Enable icons";
        };

      };
    });
    default = {};
    description = "Configure mako.";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      libnotify
      mako
    ];

    home-manager.users = mapAttrs (username: u: {
      services.mako = {
        enable = true;
        settings = {
          "actionable=true" = {
            anchor = "bottom-right";
          };
          actions = true;
          anchor = cfg.anchor;
          layer = "top";

          background-color = colors.hex.background;
          text-color = colors.hex.foreground;

          border-color = colors.hex.color5;
          border-radius = 2;

          progress-color = colors.hex.color1;

          default-timeout = 6500;
          ignore-timeout = false;

          history = false;

          icons = cfg.icons.enable;
          markup = true;

          margin = 10;

          width = 250;
          height = 100;
        };
      };
    }) users;
  };
}
