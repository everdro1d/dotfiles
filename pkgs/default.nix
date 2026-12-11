final: prev:
let
  inherit (prev) lib;
  pkgNames = lib.attrNames (
    lib.filterAttrs (
      name: type: type == "directory" && builtins.pathExists ./${name}/default.nix
    ) (builtins.readDir ./.)
  );
in
lib.genAttrs pkgNames (name: prev.callPackage ./${name} { })
