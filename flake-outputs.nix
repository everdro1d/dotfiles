{
  nixpkgs,
  flake-utils,
  ...
}
@inputs:
  let
  lib = nixpkgs.lib;
  hostsDir = ./hosts;

  hostNames = lib.attrNames (lib.filterAttrs (hostName: type:
    type == "directory" && builtins.pathExists "${hostsDir}/${hostName}/flake-configuration.nix"
  ) (builtins.readDir hostsDir));
in
(flake-utils.lib.eachDefaultSystem (system:
  let pkgs = nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  in {
    apps = import ./flake-utils/apps.nix { inherit pkgs; };
    packages = import ./flake-utils/packages.nix { inherit pkgs; };
    devShells = import ./flake-utils/shells.nix { inherit nixpkgs pkgs; };
  }
))
// {
  nixosConfigurations = lib.genAttrs hostNames (hostName:
    import "${hostsDir}/${hostName}/flake-configuration.nix" (inputs // {
      inherit hostName;
    })
  );
}
