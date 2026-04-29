{ ... }:
{
  services = {
    getty.autologinUser = "everdro1d";

    upower.enable = true;

    xserver.xkb = {
      layout = "us";
      variant = "";
    };

    # usb
    devmon.enable = true;
    udisks2.enable = true;

    gnome.gnome-keyring.enable = true;
  };
}
