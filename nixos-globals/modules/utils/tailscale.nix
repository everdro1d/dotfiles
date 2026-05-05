{ config, ... }:
# enable tailscale and setup
# dont forget to set "useRoutingFeatures" in host services config

{
  # see https://wiki.nixos.org/wiki/Tailscale
  services.tailscale.enable = true;

  networking = {
    nameservers = [ "100.100.100.100" ];
    search = [ "axolotl-beardie.ts.net" ];

    firewall = {
      trustedInterfaces = [ "tailscale0" ];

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
}
