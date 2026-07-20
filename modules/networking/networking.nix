{ hostName, ... }:
{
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
  };
}
