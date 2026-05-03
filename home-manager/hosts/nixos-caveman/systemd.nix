{ ... }:
{
  systemd.user = {
    services = {

# --- --- ONESHOT --- ---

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

      battery-notifier = {
        Unit = {
          Description = "Check battery level and notify.";
        };
        Service = {
          Type = "oneshot";
          ExecStart = [
            "/etc/profiles/per-user/everdro1d/bin/battery-notifier 100 80 50 30 20 10 5 3 2 1"
          ];
        };
        Install = {
          WantedBy = [ "default.target" ];
        };
      };

# --- --- SIMPLE --- ---

      ac-adapter-monitor = {
        Unit = {
          Description = "Monitor upower events and notify on line adapter change";
        };
        Service = {
          Type = "simple";
          Restart = "always";
          RestartSec = "5s";
          ExecStart = [
            "/etc/profiles/per-user/everdro1d/bin/ac-adapter-monitor line_power_ADP0"
          ];
        };
        Install = {
          WantedBy = [ "default.target" ];
        };
      };
    };

# --- --- TIMERS --- ---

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

      battery-notifier = {
        Unit = {
          Description = "Run battery-notifier every half minute.";
        };
        Timer = {
          OnUnitActiveSec = "30s";
          AccuracySec = "5s";
          Unit = "battery-notifier.service";
        };
        Install = {
          WantedBy = [ "timers.target" ];
        };
      };
    };
  };
}

