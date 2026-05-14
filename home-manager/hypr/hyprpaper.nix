{ inputs, pkgs, ... }:
{
  services.hyprpaper = {
    enable = true;

    settings = {
      ipc = true;
      splash = false;
    };
  };

  home.packages = [ inputs.hyprpaper-randomizer.packages.${pkgs.stdenv.hostPlatform.system}.default ];

  systemd.user = {
    services = {
      hyprpaper-randomizer = {
        Unit = {
          Description = "Change wallpaper";
        };
        Service = {
          Type = "oneshot";
          ExecStart = "/etc/profiles/per-user/everdro1d/bin/hyprpaper-randomizer";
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
}
