{ pkgs }: rec {
  btop = {
    type = "app";
    program = "${pkgs.btop}/bin/btop";
  };

  default = btop;
}
