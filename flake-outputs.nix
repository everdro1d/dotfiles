{
  nixpkgs,
  flake-utils,
  ...
}
@inputs:
  let
  lib = nixpkgs.lib;
  hostsDir = ./hosts;

  hostNames = lib.attrNames (lib.filterAttrs (name: type:
    type == "directory" && builtins.pathExists "${hostsDir}/${name}/flake-configuration.nix"
  ) (builtins.readDir hostsDir));
in
(flake-utils.lib.eachDefaultSystem (system:
  let pkgs = nixpkgs.legacyPackages.${system};
  in {
    apps = import ./flake-utils/apps.nix { inherit pkgs; };
    packages = import ./flake-utils/packages.nix { inherit pkgs; };
    devShells = import ./flake-utils/shells.nix { inherit nixpkgs pkgs; };
  }
))
// {
  nixosConfigurations = lib.genAttrs hostNames (name:
    import "${hostsDir}/${name}/flake-configuration.nix" (inputs // {
      inherit name;
    })
  );
}
