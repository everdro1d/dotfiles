{ ... }:
{
  programs = {
    bash = {
      shellAliases = {
        rebuild-flake = "sudo nixos-rebuild switch --flake $HOME/.nix-dotfiles/#nixos-virtualbox";
      };
    };
  };
}
