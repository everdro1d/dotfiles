{ self, nixpkgs, home-manager, hostName, ... } @ inputs:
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
        inputs.hyprdynamicmonitors.homeManagerModules.default
        inputs.gazelle.homeModules.gazelle
        inputs.neovim-dotfiles.homeFiles.nvimConfig
        inputs.notify-history-tui.homeManagerModules.default

        inputs.nix-styles.homeModules.default
      ];

      home-manager.users.everdro1d = {
        imports = [
          (self + /home-manager/home.nix)
          (self + /home-manager/hosts/nixos-caveman/home.nix)
        ];
      };

      home-manager.backupFileExtension = "backup";
      home-manager.extraSpecialArgs = { inherit inputs self hostName stateVersion; };
    }
  ];

  specialArgs = { inherit inputs self hostName stateVersion; };
}
