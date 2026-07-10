{ self, nixpkgs, home-manager, hostName, ...} @ inputs:
let
  stateVersion = "25.05";
in
nixpkgs.lib.nixosSystem {
  modules = [
    (self + /nixos-globals)

    ./hardware-configuration.nix
    ./modules

    home-manager.nixosModules.home-manager {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;

      home-manager.sharedModules = [
        inputs.neovim-dotfiles.homeFiles.nvimConfig
      ];

      home-manager.users.everdro1d = import (self + /home-manager/home.nix);
      home-manager.backupFileExtension = "backup";
      home-manager.extraSpecialArgs = { inherit inputs self hostName; };
    }
  ];
  specialArgs = { inherit inputs self hostName; };
}
