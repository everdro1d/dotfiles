{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    types
    mkOption
    mkEnableOption
    ;
  cfg = config.dro1dSystems.system.bootloader.grub;
in
{
  options.dro1dSystems.system.bootloader.grub = {
    enable = mkEnableOption "GRUB bootloader configuration";

    isEfi = mkOption {
      type = types.bool;
      default = true;
      description = "Whether the target system is EFI.";
    };

    devices = mkOption {
      type = with types; nullOr (listOf singleLineStr);
      default = null;
      example = [ "/dev/sda" ];
      description = "The device where GRUB should be installed. For BIOS, specify the raw disk.";
    };

    timeout = mkOption {
      type = types.int;
      default = 10;
      description = "Boot menu timeout in seconds.";
    };

    defaultEntry = mkOption {
      type = with types; either int str;
      default = "0";
      apply = toString;
      description = ''
        Index of the default menu item to be booted.
        Can also be set to "saved", which will make GRUB select
        the menu item that was used at the last boot.
      '';
    };

    theme = {
      enable = mkEnableOption "Enable theming.";

      name = mkOption {
        type = types.enum [
          "changli"
          "jinxi"
          "jiyan"
          "yinlin"
          "anke"
          "weilinai"
          "kakaluo"
          "jianxin"
          "qianxiao"
          "cartethyia"
          "younuo"
          "aemeath"
          "lynae"
          "mornye"
        ];
        default = "mornye";
        description = "The name of the selected theme as it appears in the original.";
      };

      gfxScreenSize = mkOption {
        type = types.str;
        default = "1920x1080,auto";
        description = "Set resolution of grub screen";
      };

      resolution = mkOption {
        type = types.enum [
          "1080p"
          "1920x1200"
          "2k"
          "4k"
        ];
        default = "1080p";
        description = "Set resolution of main screen";
      };
    };

    useOSProber = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to look for other operating systems.";
    };

    efiSysMountPoint = mkOption {
      type = types.str;
      default = "/boot";
      description = "The mount point of the EFI system partition (ignored in BIOS mode).";
    };
  };

  config = mkIf cfg.enable {
    boot.loader = {
      systemd-boot.enable = false;
      timeout = cfg.timeout;

      efi = mkIf cfg.isEfi {
        canTouchEfiVariables = true;
        efiSysMountPoint = cfg.efiSysMountPoint;
      };

      grub =
        let
          themePkg =
            inputs.wuthering-grub2-themes.grubThemes.${pkgs.stdenv.hostPlatform.system}."${cfg.theme.name
            }"."${cfg.theme.resolution}";
        in
        {
          enable = true;
          devices =
            if cfg.devices != null then cfg.devices else (if cfg.isEfi then [ "nodev" ] else [ "/dev/sda" ]);
          useOSProber = cfg.useOSProber;
          efiSupport = cfg.isEfi;
          configurationLimit = 30;
          default = cfg.defaultEntry;

          gfxmodeEfi  = mkIf cfg.theme.enable cfg.theme.gfxScreenSize;
          gfxmodeBios = mkIf cfg.theme.enable cfg.theme.gfxScreenSize;
          theme       = mkIf cfg.theme.enable themePkg;
          splashImage = mkIf cfg.theme.enable "${themePkg}/background.jpg";
        };
    };
  };
}
