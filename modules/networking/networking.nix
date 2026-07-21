{ self, hostName, config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption;
  cfg = config.dro1dSystems.networking;
in
{
  options.dro1dSystems.networking = {
    notify = {
      enable = mkEnableOption "Notify on networkmanager events (connect/disconnect).";
    };
  };

  config = {
    networking = {
      hostName        = "${hostName}";
      enableIPv6      = true;
      nftables.enable = true;

      networkmanager = {
        enable = true;
        insertNameservers = [
          "9.9.9.9"
          "149.112.112.112"
          "2620:fe::fe"
          "2620:fe::9"
        ];
      };

      networkmanager.dispatcherScripts = mkIf cfg.notify.enable [
        {
          source = pkgs.writeShellScript "network-notifier" (builtins.readFile (self + /utils/network-notifier));
          type = "basic";
        }
      ];
    };
  };
}
