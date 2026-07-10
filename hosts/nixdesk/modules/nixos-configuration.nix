{ self, stateVersion, inputs, pkgs, lib, ... }:
let
  themePkg = inputs.wuthering-grub2-themes.grubThemes.${pkgs.stdenv.hostPlatform.system}.younuo."1080p";
in
{
  boot.loader = {
    # ensure disabled (may have to clean up oldfiles on fresh install)
    systemd-boot.enable = false;

    timeout = 10;
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
    grub = {
      enable = true;
      device = "nodev";
      useOSProber = true;
      efiSupport = true;
      gfxmodeEfi = "1920x1080,auto";
      gfxmodeBios = "1920x1080,auto";

      default = 2;

      theme = themePkg;
      splashImage = "${themePkg}/background.jpg";
    };
  };

  networking.networkmanager.dispatcherScripts = [
    {
      source = pkgs.writeShellScript "network-notifier" (builtins.readFile (self + /utils/network-notifier));
      type = "basic";
    }
  ];

  powerManagement = {
    enable = true;
  };

  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.noto
  ];

  users.users.everdro1d = {
    extraGroups = [ "render" "input" "audio" "video" ]; # merges with base
  };

  nixpkgs = {
    config = {
      pulseaudio = true;
      allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
        "steam"
        "steam-unwrapped"
      ];
    };
  };

  environment = {
    sessionVariables = {
      # machine specific session vars here
      NIXOS_OZONE_WL = "1";
      PROTON_PASS_LINUX_KEYRING = "dbus";
    };
    variables = {
      # machine specific vars here
    };
  };

  xdg.mime.defaultApplications = {
    "image/*" = "qimgv.desktop";
    "application/pdf" = "org.qutebrowser.qutebrowser.desktop";
  };

  system.stateVersion = stateVersion;
}
