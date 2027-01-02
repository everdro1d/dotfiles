{
  self,
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.services.hyprpaper;
  users = config.dro1dSystems.system.users.users;

  darkFileContent = lib.strings.trim (builtins.readFile (self + /.is-dark));
  light-arg =
    if config.dro1dSystems.desktop.wallpapers.allowAll then
      ""
    else if (darkFileContent == "light") then
      "--light"
    else
      "--dark";

  rand_pkg = inputs.hyprpaper-randomizer.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  options.dro1dSystems.services.hyprpaper = {
    enable = mkEnableOption "Enable and setup hyprpaper.";

    randomizer = {
      enable = mkEnableOption "Enable and setup hyprpaper-randomizer.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = config.dro1dSystems.desktop.wm.hyprland.enable;
        message = "Error: cant enable ${cfg} - hyprland is not enabled.";
      }
    ];

    environment.systemPackages = [
      pkgs.hyprpaper
    ]
    ++ lib.optional cfg.randomizer.enable rand_pkg;

    home-manager = {
      users = mapAttrs (_username: _u: {
        services.hyprpaper = {
          enable = true;

          settings = {
            ipc = true;
            splash = false;
          };
        };

        systemd.user = mkIf cfg.randomizer.enable {
          services = {
            hyprpaper-randomizer = {
              Unit = {
                Description = "Change wallpaper";
                X-SwitchMethod = "restart";
                After = [ "graphical-session.target" ];
              };
              Service = {
                Type = "oneshot";
                ExecStart = "${rand_pkg}/bin/hyprpaper-randomizer ${light-arg} --fit-mode cover --multi --use-vertical";
              };
              Install = {
                WantedBy = [ "default.target" ];
              };
            };
          };

          timers = {
            hyprpaper-randomizer = {
              Unit = {
                Description = "Run wallpaper changer every 2 minutes";
              };
              Timer = {
                OnUnitActiveSec = "2min";
                AccuracySec = "5s";
                Unit = "hyprpaper-randomizer.service";
              };
              Install = {
                WantedBy = [ "timers.target" ];
              };
            };
          };
        };
      }) users;
    };
  };
}
