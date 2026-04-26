{
  description = "everdro1d's nix flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixos.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprdynamicmonitors = {
      url = "github:fiffeek/hyprdynamicmonitors";
      inputs = {
        flake-utils.follows = "flake-utils";
        nixpkgs.follows = "nixpkgs";
      };
    };

    gazelle = {
      url = "github:Zeus-Deus/gazelle-tui";
      inputs = {
        flake-utils.follows = "flake-utils";
        nixpkgs.follows = "nixpkgs";
      };
    };

    hyprpaper-randomizer = {
      url = "github:everdro1d/tiny-projects?ref=hyprpaper-randomizer";
      inputs = {
        flake-utils.follows = "flake-utils";
        nixpkgs.follows = "nixpkgs";
      };
    };

    dro1d-anyrun-plugins = {
      url = "github:everdro1d/anyrun-plugins";
      inputs = {
        flake-utils.follows = "flake-utils";
        nixpkgs.follows = "nixpkgs";
      };
    };

    neovim-dotfiles.url = "github:everdro1d/neovim-dotfiles";
  };

  outputs = {
    self,
    nixpkgs,
    nixos,
    flake-utils,
    home-manager,
    hyprdynamicmonitors,
    gazelle,
    neovim-dotfiles,
    hyprpaper-randomizer,
    dro1d-anyrun-plugins
  }
  @inputs:
    flake-utils.lib.eachDefaultSystem (system:
      let pkgs = nixpkgs.legacyPackages.${system};

      in {
        apps = import ./flake-utils/apps.nix { inherit pkgs; };
        packages = import ./flake-utils/packages.nix { inherit pkgs; };
        devShells = import ./flake-utils/shells.nix { inherit nixpkgs pkgs; };
      }
    )
    // {
      nixosConfigurations = {
        "nixos-virtualbox" = nixpkgs.lib.nixosSystem {
          modules = [
            ./hosts/virtualbox/nixos-configuration.nix
            ./hosts/virtualbox/hardware-configuration.nix

            ./nixos-packages.nix
            ./nixos-programs.nix

            home-manager.nixosModules.home-manager {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;

              home-manager.sharedModules = [
                inputs.neovim-dotfiles.homeFiles.nvimConfig
              ];

              home-manager.users.everdro1d = import ./home-manager/home.nix ;
              home-manager.backupFileExtension = "backup";
              home-manager.extraSpecialArgs = { inherit inputs; };
            }
          ];
          specialArgs = { inherit inputs; };
        };

        "nixos-caveman" = nixpkgs.lib.nixosSystem {
          modules = [
            ./hosts/caveman/nixos-configuration.nix
            ./hosts/caveman/hardware-configuration.nix

            ./nixos-packages.nix
            ./hosts/caveman/modules/packages.nix

            ./nixos-programs.nix
            ./hosts/caveman/modules/programs.nix

            ./nixos-security.nix
            ./hosts/caveman/modules/security.nix

            ./nixos-services.nix
            ./hosts/caveman/modules/services.nix

            home-manager.nixosModules.home-manager {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;

              home-manager.sharedModules = [
                inputs.hyprdynamicmonitors.homeManagerModules.default
                inputs.gazelle.homeModules.gazelle
                inputs.neovim-dotfiles.homeFiles.nvimConfig
              ];

              home-manager.users.everdro1d = {
                imports = [
                  ./home-manager/home.nix
                  ./home-manager/hosts/caveman/home.nix
                ];
              };

              home-manager.backupFileExtension = "backup";
              home-manager.extraSpecialArgs = { inherit inputs; };
            }
          ];

          specialArgs = { inherit inputs; };
        };
      };
    };
}
