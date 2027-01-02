{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkOption
    mkEnableOption
    types
    ;

  cfg = config.dro1dSystems.libraries.java;
in
{
  options.dro1dSystems.libraries.java = {
    enable = mkEnableOption "Enable java and jdk globally.";

    jdkPackage = mkOption {
      type = types.package;
      default = pkgs.jdk21;
      defaultText = lib.literalExpression "pkgs.jdk21";
      description = "Java JDK package to install. (`/run/current-system/sw/lib/openjdk`)";
    };
  };

  config = mkIf cfg.enable {
    programs.java = {
      enable = true;
      # setup jdk path to /run/current-system/sw/lib/openjdk
      package = cfg.jdkPackage;
    };
  };
}
