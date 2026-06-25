{ ... }:
{
  programs = {
    bash = {
      shellAliases = {
        rebuild-flake = "sudo nixos-rebuild switch --flake $NIX_DOTFILES/#nixos-virtualbox";
      };
    };
  };
}
