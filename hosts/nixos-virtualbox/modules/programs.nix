{ self, ... }:
{
  programs = {
    bash = {
      shellAliases = {
        rebuild-flake-virtualbox = "sudo nixos-rebuild switch --flake ${self}/#nixos-virtualbox";
      };
    };
  };
}
