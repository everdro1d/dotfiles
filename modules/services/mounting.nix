{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkOption types mkEnableOption optionals;
  cfg = config.dro1dSystems.services.mounting;

  # wrapper for window rules and such
  run-bashmount = pkgs.writeShellScriptBin "run-bashmount" ''
    pgrep -x "bashmount" > /dev/null || kitty --class bashmount bashmount
  '';
in
{
  options.dro1dSystems.services.mounting = mkOption {
    type = types.submodule ({ ... }: {
      options = {

        enable = mkEnableOption "Automate mounting and proper power management for devices.";

        harden = mkOption {
          type = types.bool;
          default = false;
          description = "Enable USB-specific security hardening.";
        };

        powerManagement = mkOption {
          type = types.bool;
          default = false;
          description = "Enable aggressive power savings for connected storage.";
        };

        mountPath = mkOption {
          type = types.str;
          default = "/run/media";
          description = "The base directory where devices are automatically mounted.";
        };

        tui = {
          enable = mkEnableOption "Enable bashmount - mounting tui.";
        };
      };
    });
    default = {};
    description = "Mounting automation, security, and power management.";
  };

  config = mkIf cfg.enable {
    services = {

      udisks2 = {
        enable = true;
        settings = {
          "mount_options.conf" = {
            defaults = {
              # nosuid: prevents set-user-ID executables on the drive from running as root
              # nodev: blocks access to special hardware device files
              allow = "nosuid,nodev,nofail,noatime,uid=$UID,gid=$GID";
            };
          };
        };
      };

      devmon.enable = true;
    };

    # pwr off safely on unmount of drive
    systemd.services.devmon.serviceConfig.ExecStart = lib.mkForce [
      ""
        "${pkgs.udevil}/bin/devmon --unmount-removable --detach-on-unmount"
    ];

    # ensure port depowers after unmount
    hardware.usbStorage.manageShutdown = true;

    environment.systemPackages = with pkgs; [
      exfat      # SD cards and LFS
      ntfs3g     # Fix dirty windows drives
      dosfstools # FAT32 (EFI & USBs)
      cifs-utils # SMB/CIFS Net Shares
    ] ++ optionals (cfg.tui.enable) [ bashmount run-bashmount ];

    services.tlp = mkIf cfg.powerManagement {
      # ensure enabled
      enable = true;
      settings = {
        USB_AUTOSUSPEND = 1;

        USB_EXCLUDE_AUDIO = 1; # exclude audio interfaces
        USB_EXCLUDE_PHONE = 1; # allow phone charging

        SATA_LINKPWR_ON_BAT = "MED_POWER_SAVING";
        SATA_LINKPWR_ON_AC = "MAX_PERFORMANCE";
      };
    };

    services.usbguard = mkIf cfg.harden {
      enable = true;
      implicitPolicyTarget = "block"; # block unknown devices by default
      # see blocked:  sudo usbguard list-devices
      # temp unblock: sudo usbguard allow-device <ID>
      # perm unblock: sudo usbguard allow-device -p <ID>
    };
  };
}
