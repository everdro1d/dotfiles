{ self, nixpkgs, home-manager, ...} @ inputs:
nixpkgs.lib.nixosSystem {
  modules = [
    ./hardware-configuration.nix

    (self + /nixos-global-configuration.nix)
    ./nixos-configuration.nix

    (self + /nixos-packages.nix)
    (self + /nixos-programs.nix)
    (self + /nixos-security.nix)
    (self + /nixos-services.nix)

    home-manager.nixosModules.home-manager {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;

      home-manager.sharedModules = [
        inputs.neovim-dotfiles.homeFiles.nvimConfig
      ];

      home-manager.users.everdro1d = import (self + /home-manager/home.nix);
      home-manager.backupFileExtension = "backup";
      home-manager.extraSpecialArgs = { inherit inputs self; };
    }
  ];
  specialArgs = { inherit inputs self; };
}
