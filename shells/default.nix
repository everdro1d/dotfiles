{ pkgs }:
let
  inherit (pkgs) lib;

  shellFiles = builtins.filter (
    path: path != ./default.nix && lib.hasSuffix ".nix" (toString path)
  ) (lib.filesystem.listFilesRecursive ./.);

  mkName =
    path:
    let
      # Strip the ./shells/ prefix (e.g. "/languages/python.nix" -> "languages/python.nix")
      relPath = lib.removePrefix (toString ./. + "/") (toString path);
      noExt = lib.removeSuffix ".nix" relPath;
      parts = lib.splitString "/" noExt;
    in
    # Keep "default" as the root default shell (`nix develop`), otherwise join with "-"
    if lib.last parts == "default" then
      "default"
    else
      lib.concatStringsSep "-" parts;
in
builtins.listToAttrs (
  map (path: {
    name = mkName path;
    value = pkgs.callPackage path { };
  }) shellFiles
)
