{ ... }:
{
  networking.firewall = {
    enable    = true;
    allowPing = false;

    allowedTCPPorts      = [ ];
    allowedTCPPortRanges = [ ];

    allowedUDPPorts      = [ ];
    allowedUDPPortRanges = [ ];
  };
}
