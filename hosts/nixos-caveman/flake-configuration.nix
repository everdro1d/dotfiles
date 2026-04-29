{ self, nixpkgs, home-manager, ... } @ inputs:
nixpkgs.lib.nixosSystem {
  modules = [
    ./hardware-configuration.nix

    (self + /nixos-global-configuration.nix)
    ./nixos-configuration.nix

    (self + /nixos-packages.nix)
    ./modules/packages.nix

    (self + /nixos-programs.nix)
    ./modules/programs.nix

    (self + /nixos-security.nix)
    ./modules/security.nix

    (self + /nixos-services.nix)
    ./modules/services.nix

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
          (self + /home-manager/home.nix)
          (self + /home-manager/hosts/nixos-caveman/home.nix)
        ];
      };

      home-manager.backupFileExtension = "backup";
      home-manager.extraSpecialArgs = { inherit inputs self; };
    }
  ];

  specialArgs = { inherit inputs self; };
}
