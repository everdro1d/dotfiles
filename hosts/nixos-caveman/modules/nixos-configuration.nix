{ self, stateVersion, inputs, pkgs, lib, ... }:
let
  themePkg = inputs.wuthering-grub2-themes.grubThemes.${pkgs.stdenv.hostPlatform.system}.mornye."1920x1200";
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

      default = 2;

      theme = themePkg;
      splashImage = "${themePkg}/background.jpg";
    };
  };
}
