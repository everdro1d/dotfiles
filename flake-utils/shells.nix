{ nixpkgs, pkgs, ... }: 
with pkgs; rec {
  kitty = mkShell { buildInputs = [ vim ]; };
  default = kitty;
}
