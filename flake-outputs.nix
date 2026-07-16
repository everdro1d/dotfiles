{
  nixpkgs,
  ...
}
@inputs:
  let
  lib = nixpkgs.lib;
  hostsDir = ./hosts;

  hostNames = lib.attrNames (lib.filterAttrs (hostName: type:
    type == "directory" && builtins.pathExists "${hostsDir}/${hostName}/flake-configuration.nix"
  ) (builtins.readDir hostsDir));
in {
  nixosConfigurations = lib.genAttrs hostNames (hostName:
    import "${hostsDir}/${hostName}/flake-configuration.nix" (inputs // {
      inherit hostName;
    })
  );
}
