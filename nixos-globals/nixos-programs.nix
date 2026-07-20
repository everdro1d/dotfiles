{ lib, pkgs, ... }:
{
  programs = {

    bash = {
      shellAliases = {
        # use nvim git tools from cli
        neogit = "nvim -c Neogit";
        codediff = "nvim -c CodeDiff";

        "cl" = "clipse -a";
      };
    };

    java = { # setup jdk path to /run/current-system/sw/lib/openjdk
      enable = true;
      package = pkgs.jdk21;
    };
  };
}
