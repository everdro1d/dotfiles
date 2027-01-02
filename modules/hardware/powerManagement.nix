{
  self,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.hardware.powerManagement;
  users = config.dro1dSystems.system.users.users;

  battery-notifier = pkgs.writeScriptBin "battery-notifier" (
    builtins.readFile (self + /utils/battery-notifier)
  );
  ac-adapter-monitor = pkgs.writeScriptBin "ac-adapter-monitor" (
    builtins.readFile (self + /utils/ac-adapter-monitor)
  );
in
{
  options.dro1dSystems.hardware.powerManagement = {
    enable = mkEnableOption "Enable and setup powerManagement";

    notify = mkEnableOption "Enable power notifications";

    chargingLimit = mkEnableOption "Limit charging to START<=30% && STOP>=90%";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = lib.optionals cfg.notify [
      pkgs.libnotify # ensure installed

      battery-notifier
      ac-adapter-monitor
      pkgs.acpi # dependency of ac-adapter-monitor
    ];

    powerManagement = {
      enable = true;
    };

    services = {
      upower.enable = true;

      logind.settings.Login = {
        HandleLidSwitch = "suspend";
        HandleLidSwitchExternalPower = "suspend";
        HandleLidSwitchDocked = "ignore";
      };

      tlp = {
        enable = true;
        settings = {
          CPU_SCALING_GOVERNOR_ON_AC = "performance";
          CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

          CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
          CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
        }
        // lib.optionalAttrs cfg.chargingLimit {
          # Causes issues with battery level calibration
          START_CHARGE_THRESH_BAT0 = 30; # 30 and below it starts to charge
          STOP_CHARGE_THRESH_BAT0 = 90; # 90 and above it stops charging
        };
      };
    };

    home-manager.users = mapAttrs (_username: _u: {
      systemd.user = {
        services = {
          battery-notifier = {
            Unit = {
              Description = "Check battery level and notify.";
            };
            Service = {
              Type = "oneshot";
              ExecStart = [
                "${battery-notifier} 100 80 50 30 20 10 5 3 2 1"
              ];
            };
            Install = {
              WantedBy = [ "default.target" ];
            };
          };

          ac-adapter-monitor = {
            Unit = {
              Description = "Monitor upower events and notify on line adapter change";
            };
            Service = {
              Type = "simple";
              Restart = "always";
              RestartSec = "5s";
              ExecStart = [
                "${ac-adapter-monitor} line_power_ADP0"
              ];
            };
            Install = {
              WantedBy = [ "default.target" ];
            };
          };
        };

        # --- --- TIMERS --- ---

        timers = {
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
    }) users;
  };
}
