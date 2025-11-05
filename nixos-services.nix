{ config, pkgs, ... }:
{
  getty.autologinUser = "everdro1d";

  upower.enable = true;

  xserver.xkb = {
    layout = "us";
    variant = "";
  };
}
