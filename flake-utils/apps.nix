{ pkgs }: rec {
  htop = {
    type = "app";
    program = "${pkgs.htop}/bin/htop";
  };
  default = htop;
}
