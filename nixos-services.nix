{ pkgs, ... }:
{
  getty.autologinUser = "everdro1d";

  xserver.xkb = {
    layout = "us";
    variant = "";
  };
}
