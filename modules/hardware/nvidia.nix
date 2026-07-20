{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.dro1dSystems.hardware.nvidia;
in
{
  options.dro1dSystems.hardware.nvidia.enable = mkEnableOption "Enable and setup NVIDIA hardware";

  config = mkIf cfg.enable {
    hardware = {
      graphics.enable = true;
      nvidia = {
        open = true;
        modesetting.enable = true;
      };
    };
    services.xserver.videoDrivers = [
      "nvidia"
    ];

    environment.sessionVariables = {
      LIBVA_DRIVER_NAME = "nvidia";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      NVD_BACKEND = "direct";
    };
  };
}
