{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;

  cfg = config.dro1dSystems.hardware.tablet;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.hardware.tablet.enable =
    mkEnableOption "Enable and setup OpenTabletDriver hardware";

  config = mkIf cfg.enable {
    hardware = {
      opentabletdriver.enable = true;
      uinput.enable = true;
    };

    dro1dSystems.system.users.defaults.extraGroups = [ "uinput" ];

    home-manager.users = mapAttrs (_username: _u: {
      home.file.".config/OpenTabletDriver/Presets/huion.json".source =
        ./tablet-presets/gt-huion-kp24-4k.json;
    }) users;
  };
}
