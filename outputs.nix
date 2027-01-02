{
  self,
  nixpkgs,
  home-manager,
  ...
}@inputs:
let
  inherit (nixpkgs) lib;
  inherit (lib) genAttrs attrNames filterAttrs;

  # host autodiscovery
  hostsDir = ./hosts;
  hostNames = attrNames (
    filterAttrs (
      hostName: type: type == "directory" && builtins.pathExists "${hostsDir}/${hostName}/default.nix"
    ) (builtins.readDir hostsDir)
  );

  # devShells need this to be specified, update list when a different system gets added
  systems = [ "x86_64-linux" ];
  forAllSystems = genAttrs systems;

  # template autodiscovery
  templatesDir = ./templates;
  templateNames = attrNames (
    filterAttrs (_name: type: type == "directory") (builtins.readDir templatesDir)
  );

  mkPkgs =
    system:
    import nixpkgs {
      inherit system;
      overlays = [ (import ./pkgs) ];
      config.allowUnfree = true;
    };
in
{
  nixosConfigurations = genAttrs hostNames (
    hostName:
    let
      specialArgs = { inherit inputs self; };
    in
    lib.nixosSystem {
      inherit specialArgs;

      modules = [
        { networking.hostName = hostName; }

        ./modules
        inputs.nix-secrets.nixosModules.default

        home-manager.nixosModules.home-manager
        {
          # see system/home-manager module for other cfgs
          home-manager.extraSpecialArgs = specialArgs;
        }

        (hostsDir + "/${hostName}/default.nix")
        (hostsDir + "/${hostName}/hardware-configuration.nix")
      ];
    }
  );

  devShells = forAllSystems (system: import ./shells { pkgs = mkPkgs system; });

  templates = genAttrs templateNames (name: {
    path = templatesDir + "/${name}";
    description = "${name} flake template";
  });

  # documentation `nix build .#docs`
  packages = forAllSystems (
    system:
    import ./docs.nix {
      pkgs = mkPkgs system;
      inherit lib inputs self;
    }
  );
}
