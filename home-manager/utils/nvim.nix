{ pkgs, ... }:
{
  programs.neovim = {
    enable = true;

    extraPackages = with pkgs; [
      ripgrep
      fd
      gcc
      tree-sitter
    ];
  };
}
