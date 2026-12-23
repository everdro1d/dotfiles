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

        dispatcherScripts = mkIf cfg.notify.enable [
          {
            source = pkgs.writeShellScript "network-notifier" (builtins.readFile (self + /utils/network-notifier));
            type = "basic";
          }
        ];

        # This is usually the network router's DNS
        # basically:
        # - set a low priority to default NM interface (higher # == lower prio)
        # - disable DNSSEC and DoT (allow connections to .lan w/o these)
        connectionConfig = {
          "connection.dnssec" = 0;
          "connection.dns-over-tls" = 0;
          "ipv4.dns-priority" = 200;
          "ipv4.dns-search" = "~lan";
          "ipv6.dns-priority" = 200;
        };
      };
    };

    services.resolved = {
      enable = true;
      settings.Resolve = {
        DNS = [
          "9.9.9.9#dns.quad9.net"
          "2620:fe::fe#dns.quad9.net"
        ];
        FallbackDNS = [
          "149.112.112.112#dns.quad9.net"
          "2620:fe::9#dns.quad9.net"
        ];
        # alternatively "allow-downgrade". Has some problems though and Q9
        # already does auth checks anyway.
        DNSSEC = "true";
        # consider setting opportunistic on portable systems for captive portals and unsupported internal DNS
        # Has some follow-up problems in regard to maintaining secure connections if it fails once
        DNSOverTLS = "true";
        Domains = [ "~." ];
      };
    };
  };
}
