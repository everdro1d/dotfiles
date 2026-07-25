{ config, lib, ... }:
{
  dro1dSystems.applications.waybar.barLayout = {
    modules-left = [
      "ext/workspaces"
      "custom/divider"
      "idle_inhibitor"
      "wireplumber"
      "group/group-left"
      "mpris"
      "custom/divider"
    ];

    modules-center = [
      "hyprland/window"
    ];

    modules-right = [
      "custom/divider"
      "tray"
      "battery"
      "group/group-right"
      "custom/divider"
      "clock"
      "custom/divider"
      "custom/powermenu"
    ];

    # GROUPS ---------------
    "group/group-left" = {
      orientation = "horizontal";
      drawer = {
        transition-duration = 500;
        children-class = "group-left";
        transition-left-to-right = true;
        click-to-reveal = true;
        start-expanded = true;
      };
      modules = builtins.filter (s: s != "") [
        "custom/right-arrow"
        "custom/theme-switch"
        (lib.optionalString config.dro1dSystems.services.hyprpaper.randomizer.enable "custom/hyprpaper-randomizer-cycle")
        "keyboard-state"
        "backlight"
      ];
    };

    "group/group-right" = {
      orientation = "horizontal";
      drawer = {
        transition-duration = 500;
        children-class = "group-right";
        transition-left-to-right = false;
        click-to-reveal = true;
        start-expanded = true;
      };
      modules = [
        "custom/left-arrow"
        "network"
        "bluetooth"
        "custom/notifications"
        # "cpu"
        # "temperature"
        # "memory"
      ];
    };
  };
}
