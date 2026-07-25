{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkEnableOption;
  cfg = config.dro1dSystems.services.tailscale;
in
{
  options.dro1dSystems.services.tailscale.enable = mkEnableOption "Tailscale enable & setup";

  config = mkIf cfg.enable {

    # install globally to utilize taildrop
    environment.systemPackages = with pkgs; [
      tailscale
    ];

    # see https://wiki.nixos.org/wiki/Tailscale
    services.tailscale = {
      enable = true;
      useRoutingFeatures = "client";
    };

    networking = {
      nameservers = [ "100.100.100.100" ];
      search = [ "axolotl-beardie.ts.net" ];

      firewall = {
        trustedInterfaces = [ config.services.tailscale.interfaceName ];

        # allows direct P2P conn.
        allowedUDPPorts = [ config.services.tailscale.port ];
      };
    };

    systemd = {
      services = {
        tailscaled.serviceConfig.Environment = [
          "TS_DEBUG_FIREWALL_MODE=nftables"
        ];
      };

      network.wait-online.enable = false;
    };

    boot.initrd.systemd.network.wait-online.enable = false;
  };
}
