{ config, pkgs, lib, ... }:

{
  programs.waybar = {
    enable = true;
    style = builtins.readFile ./raw/waybar-style.css;

    settings = [{
      layer = "top";
      position = "top";
      mode = "dock";
      exclusive = true;
      passthrough = false;

      modules-left = [
        "hyprland/workspaces"
	"custom/divider"
	"keyboard-state"
	"backlight"
	"pulseaudio"
	"custom/divider"
      ];

      modules-center = [
        "hyprland/window"
      ];

      modules-right = [
	"custom/divider"
	  #"cpu"
	  #"temperature"
	"network"
	"bluetooth"
	"memory"
	"battery"
	"tray"
	"custom/divider"
        "clock"
        "custom/powermenu"
      ];

      "hyprland/workspaces" = {
        on-click = "activate";
        all-outputs = true;
      };

      keyboard-state = {
        numlock = true;
        capslock = true;
	scrolllock = true;
        format = {
          "numlock" = "N:{icon} ";
	  "capslock" = "C:{icon} ";
	  "scrolllock" = "S:{icon} ";
	};
        format-icons = {
            locked = "";
            unlocked = "";
        };
      };

      battery = { format = "󰁹 {capacity}%"; };
      
      cpu = {
        interval = 10;
        format = "󰻠 {}%";
        max-length = 10;
        on-click = "";
      };
      
      memory = {
        interval = 30;
        format = "  {}%";
        format-alt = " {used:0.1f}G";
        max-length = 10;
      };

      tray = {
        icon-size = 13;
        tooltip = false;
        spacing = 10;
      };

      network = {
        interval = 1;
        format-alt = "{ifname}: {ipaddr}/{cidr}";
        format-disconnected = "Disconnected 󰖪 ";
        format-ethernet = "{ifname}: {ipaddr}/{cidr} 󰖩  up: {bandwidthUpBits} down: {bandwidthDownBits}";
        format-linked = "{ifname} (No IP) 󰖩 ";
        format-wifi = "{essid} ({signalStrength}%) 󰖩 ";

        on-click-right = "kitty --class gazelle -e 'gazelle'";
      };

      clock = {
        format = "{:%d - %I:%M}";
        tooltip-format = ''
          <big>{:%Y %B}</big>
          <tt><small>{calendar}</small></tt>'';
      };

      pulseaudio = {
        format = "{icon} {volume}%";
        tooltip = false;
        format-muted = " M";
        on-click = "pamixer -t";
        on-scroll-up = "pamixer -i 5";
        on-scroll-down = "pamixer -d 5";
        scroll-step = 5;
        format-icons = {
          headphone = "";
          hands-free = "";
          headset = "";
          phone = "";
          portable = "";
          car = "";
          default = [ "" "" ];
        };
      };

      backlight = {
        device = "amdgpu_bl1";
        format = "{icon} {percent}%";
	format-icons = {
	  default = [""];
	};
      };

      bluetooth = {
        format-on = " {num_connections}";
	format-off = "";
        format-disabled = "󰂲";
        format-connected = " {device_alias}"; # Display connected device alias
	format-connected-battery = " {device_alias} {device_battery_percentage}%";

	tooltip-format = "{controller_alias}\t{controller_address}\n\n{num_connections} connected";
	tooltip-format-connected = "{controller_alias}\t{controller_address}\n\n{num_connections} connected\n\n{device_enumerate}";
	tooltip-format-enumerate-connected = "{device_alias}\t{device_address}";
	tooltip-format-enumerate-connected-battery = "{device_alias}\t{device_address}\t{device_battery_percentage}%";

        on-click = "kitty --class bluetui -e 'bluetui'";
      };


      "custom/divider" = {
        format = " | ";
        interval = "once";
        tooltip = false;
      };

      "hyprland/window" = {
        separate-outputs = true;
	max-length = 100;
      };

      "custom/powermenu" = {
        format = "⏻";
	tooltip = false;
        on-click = "wlogout";
      };
    }];
  };
}
