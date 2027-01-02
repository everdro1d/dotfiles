{
  description = "Bare files flake";

  outputs =
    { self, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems =
        f:
        builtins.listToAttrs (
          map (system: {
            name = system;
            value = f system;
          }) systems
        );
    in
    {
      # remove this if the only use is an import statement (no pkg needed)
      packages = forAllSystems (_system: {
        default = self;
      });

      # example home-manager config file flake usage
      homeManagerModules.default = {
        home.file.".config/something" = {
          source = ./.;
          recursive = true;
        };
      };
    };
}
