{
  self,
  nixpkgs,
  home-manager,
  ...
}
@inputs:
let
  lib = nixpkgs.lib;
  hostsDir = ./hosts;

  hostNames = lib.attrNames (lib.filterAttrs (hostName: type:
    type == "directory" && builtins.pathExists "${hostsDir}/${hostName}/default.nix"
  ) (builtins.readDir hostsDir));
in {
  nixosConfigurations = lib.genAttrs hostNames (hostName:
    let
      specialArgs = { inherit inputs self hostName; };
    in nixpkgs.lib.nixosSystem {
      inherit specialArgs;

      modules = [
        (./modules)

        home-manager.nixosModules.home-manager {
          # see system/home-manager module for other cfgs
          home-manager.extraSpecialArgs = specialArgs;
        }

        (hostsDir + "/${hostName}/default.nix")
        (hostsDir + "/${hostName}/hardware-configuration.nix")
      ];
    }
  );
}
