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
	"pulseaudio"
	"network"
	"custom/divider"
      ];

      modules-center = [
        "hyprland/window"
      ];

      modules-right = [
	"custom/divider"
	"cpu"
	"memory"
	"temperature"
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
        format-muted = " Muted";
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
          default = [ "" "" "" ];
        };
      };

      "pulseaudio#microphone" = {
        format = "{format_source}";
        tooltip = false;
        format-source = "{volume}%";
        format-source-muted = "Muted";
        on-click = "pamixer --default-source -t";
        on-scroll-up = "pamixer --default-source -i 5";
        on-scroll-down = "pamixer --default-source -d 5";
        scroll-step = 5;
      };

      "custom/divider" = {
        format = " | ";
        interval = "once";
        tooltip = false;
      };

      "custom/powermenu" = {
        format = "⏻";
	tooltip = false;
	menu = "on-click";
	menu-file = "./raw/power-menu.xml";
	menu-actions = {
          "shutdown" = "shutdown";
	  "reboot" = "reboot";
	  "suspend" = "systemctl suspend";
	  "hibernate" = "systemctl hibernate";
	};
      };
    }];
  };
}
