{ ... }:
{
  programs = {
    bash = {
      shellAliases = {
        rebuild-flake-virtualbox = "sudo nixos-rebuild switch --flake $HOME/.nix-dotfiles/#nixos-virtualbox";
      };
    };
  };
}
