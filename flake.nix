{
  description = "everdro1d's nix flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

    in with pkgs; {
      packages.${system} = rec {
        hello = pkgs.hello;
        default = hello;
      };

      devShells.${system} = rec {
        kitty = mkShell { buildInputs = [ hello ]; };
        default = kitty;
      };

      apps.${system} = rec {
        htop = {
          type = "app";
          program = "${pkgs.htop}/bin/htop";
        };
        default = htop;
      };

      nixosConfigurations = {
        "nixos" = nixpkgs.lib.nixosSystem {
          modules = [ 
            ./hosts/default/nixos-configuration.nix
            ./hosts/default/hardware-configuration.nix
          ];
          specialArgs = { inherit pkgs; };
        };
      };
    };
}
