{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkEnableOption
    mkOption
    types
    ;

  cfg = config.dro1dSystems.applications.proton-pass;
in
{
  options.dro1dSystems.applications.proton-pass = {
    enable = mkEnableOption "Enable and setup proton pass.";

    useGnomeKeyring = mkOption {
      type = types.bool;
      default = true;
      description = "Use the gnome-keyring for secrets";
    };

    cli = {
      enable = mkEnableOption "Enable the proton-pass-cli";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.proton-pass
    ]
    ++ lib.optional cfg.cli.enable pkgs.proton-pass-cli;

    environment.sessionVariables.PROTON_PASS_LINUX_KEYRING = mkIf cfg.useGnomeKeyring "dbus";
    dro1dSystems.services.gnome-keyring.enable = mkIf cfg.useGnomeKeyring true;
  };
}
