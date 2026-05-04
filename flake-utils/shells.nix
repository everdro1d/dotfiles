{ nixpkgs, pkgs, ... }:
with pkgs; rec {
  kitty = mkShell { buildInputs = [ vim ]; };
  nvim = pkgs.mkShell {
    packages = with pkgs; [
      neovim
      gcc
      clang
      tree-sitter
    ];
  };

  default = kitty;
}
