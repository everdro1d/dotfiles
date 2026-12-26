{ config, lib, ... }:
let
  cfg = config.dro1dSystems.containers.name;
in {
  options.dro1dSystems.containers.name = {
    enable = lib.mkEnableOption "<name> container";
  };

  config = lib.mkIf cfg.enable {
    # containers.name = {
    #   autoStart = true;
    #   privateNetwork = true;
    # };
  };
}
