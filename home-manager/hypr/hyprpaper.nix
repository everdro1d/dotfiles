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
      wallpaper-change = {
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
      wallpaper-change = {
        Unit = {
          Description = "Run wallpaper changer every 2 minutes";
        };
        Timer = {
          OnUnitActiveSec = "2min";
          AccuracySec = "5s";
          Unit = "wallpaper-change.service";
        };
        Install = {
          WantedBy = [ "timers.target" ];
        };
      };
    };
  };
}
