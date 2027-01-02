{
  self,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkOption
    mkEnableOption
    mapAttrs
    types
    ;
  inherit (config.nix-styles) colors;

  cfg = config.dro1dSystems.applications.waybar;
  users = config.dro1dSystems.system.users.users;

  opactiyOrDefault =
    val: if config.dro1dSystems.desktop.setup.transparency.enable then val else "1.0";
in
{
  options.dro1dSystems.applications.waybar = {
    enable = mkEnableOption "Enable and setup waybar";

    barLayout = mkOption {
      type = with types; attrsOf anything;
      default = null;
      description = "Layout for bar config - appends to 'programs.waybar.settings.main'.";
      example = {
        modules-right = [
          "tray"
          "clock"
          "network"
          "bluetooth"
          "cpu"
          "temperature"
          "memory"
        ];
      };
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.barLayout != null;
        message = "Error: applications.waybar.barLayout must be defined when applications.waybar is enabled.";
      }
    ];

    environment.systemPackages = with pkgs; [
      waybar
    ];

    home-manager.users = mapAttrs (_username: _u: {
      programs.waybar = {
        enable = true;
        style =
          let
            module-bg =
              if config.nix-styles.isDark then
                colors.inner.rgb.color0
              else
                colors.inner.rgb.active-tab-background;
            font-size = if config.dro1dSystems.system.isPortable then "12" else "11";
          in
          ''
            #waybar {
                font-size: ${font-size}px;
                font-family: '${config.dro1dSystems.desktop.fonts.default.name}',monospace;
            }

            @define-color bar-background rgba(${colors.inner.rgb.background},${opactiyOrDefault "0.8"}); /* bar background - bak:rgba(43, 46, 55, 0.6) */
            @define-color module-background rgba(${module-bg},${opactiyOrDefault "0.8"}); /* module background - bak:rgba(59,62,71,0.8) */

            @define-color active-workspace-background ${colors.hex.waybar-active-workspace-background}; /* active workspace background */
            @define-color inactive-workspace-background ${colors.hex.inactive-tab-background}; /* inactive workspace background */

            @define-color foreground ${colors.hex.foreground}; /* foreground - bak:b8b8b8*/
            @define-color active-workspace-foreground ${colors.hex.waybar-active-workspace-foreground}; /* foreground - bak:b8b8b8*/
            @define-color foreground-dull rgba(${colors.inner.rgb.foreground},${opactiyOrDefault "0.4"}); /* foreground secondary */

            @define-color urgent-red-workspace-background ${colors.hex.color1}; /* urgent red */
            @define-color bluetooth-blue-active ${colors.hex.color12}; /* bluetooth blue */
            @define-color warning-orange-foreground ${colors.hex.color16}; /* warning orange - bak:a16946 */
            @define-color charging-green-foreground ${colors.hex.color2};

            ${builtins.readFile ./waybar-style.css}
          '';

        # assign defaults that should apply to all host's waybars here
        # bar settings(layouts) are defined in home host configurations
        settings.main = lib.mkMerge [
          {
            layer = "top";
            position = "top";
            mode = "dock";
            exclusive = true;
            passthrough = false;
          }
          cfg.barLayout
          (import ./waybar-modules.nix {
            inherit
              self
              config
              lib
              pkgs
              ;
          })
        ];
      };

    }) users;
  };
}
