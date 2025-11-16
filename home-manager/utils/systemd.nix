{ config, ... }:
{
  systemd.user = {
    services = {
      wallpaper-change = {
        Unit = {
          Description = "Change wallpaper";
        };
        Service = {
          Type = "oneshot";
          ExecStart = "${config.home.homeDirectory}/.config/hypr/scripts/change-wallpaper.sh";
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

