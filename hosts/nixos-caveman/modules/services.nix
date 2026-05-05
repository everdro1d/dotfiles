{ ... }:
{
  services = {
    logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "suspend";
      HandleLidSwitchDocked = "ignore";
    };

    gnome = {
      gnome-keyring.enable = true;
      gcr-ssh-agent.enable = false;
    };

    tlp = {
      enable = true;
      settings = {
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

        CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";

        # Causes issues with battery level calibration
        START_CHARGE_THRESH_BAT0 = 30; # 30 and below it starts to charge
        STOP_CHARGE_THRESH_BAT0 = 90;  # 90 and above it stops charging
      };
    };

    # set host specific options
    tailscale = {
      useRoutingFeatures = "client";
    };
  };
}
