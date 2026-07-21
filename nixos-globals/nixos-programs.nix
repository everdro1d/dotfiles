{ lib, pkgs, ... }:
{
  programs = {

    bash = {
      shellAliases = {
        "cl" = "clipse -a";
      };
    };

  };
}
