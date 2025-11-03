{ config, pkgs, ... }:
{
  hyprland.enable = true;
  git.enable = true;
  neovim.enable = true;
  firefox.enable = true;

  bash.shellAliases = {
    vim = "nvim";
    vi = "nvim";
    ":q" = "exit";
  };
}
