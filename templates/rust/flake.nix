{
  description = "Basic Rust project";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      eachSystem =
        f:
        nixpkgs.lib.foldl' nixpkgs.lib.recursiveUpdate { } (
          map (system: nixpkgs.lib.mapAttrs (_: value: { ${system} = value; }) (f system)) systems
        );
    in
    eachSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        manifest = (pkgs.lib.importTOML ./Cargo.toml).package;

        pkg-crate = pkgs.rustPlatform.buildRustPackage {
          pname = manifest.name;
          version = manifest.version;
          src = pkgs.lib.fileset.toSource {
            root = ./.;
            fileset = pkgs.lib.fileset.unions [
              ./Cargo.toml
              ./Cargo.lock
              ./crates
            ];
          };
          cargoLock.lockFile = ./Cargo.lock;
        };
      in
      {
        packages.default = pkg-crate;

        apps.default = {
          type = "app";
          program = "${pkg-crate}/bin/${pkg-crate.pname}";
        };

        devShells.default = pkgs.mkShell {
          inputsFrom = [ pkg-crate ];
          packages = with pkgs; [
            rust-analyzer
            clippy
            rustfmt
          ];
          RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
        };

        checks.default = pkg-crate;
      }
    );
}
