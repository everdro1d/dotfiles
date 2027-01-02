{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.dro1dSystems.applications.jetbrains.idea;
in
{
  options.dro1dSystems.applications.jetbrains.idea.enable =
    mkEnableOption "Enable and setup JetBrain's IntelliJ IDEA";

  config = mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.intellij-idea
    ];

    dro1dSystems.libraries.java.enable = true;
  };
}
