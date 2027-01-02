{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.security.nix-secrets) secrets;

  caCert = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
in
{
  # only portable systems have wifi
  networking.networkmanager.ensureProfiles = lib.mkIf config.dro1dSystems.system.isPortable {
    environmentFiles = [ secrets."wifi/env".path ];

    profiles = {
      "$WIFI_1_SSID" = {
        connection = {
          id = "$WIFI_1_SSID";
          type = "wifi";
          autoconnect = true;
        };
        wifi = {
          ssid = "$WIFI_1_SSID";
          mode = "infrastructure";
        };
        wifi-security = {
          key-mgmt = "wpa-psk";
          psk = "$WIFI_1_PSK";
        };
      };

      "$ENTERPRISE_1_SSID" = {
        connection = {
          id = "$ENTERPRISE_1_SSID";
          type = "wifi";
          autoconnect = true;
        };
        wifi = {
          ssid = "$ENTERPRISE_1_SSID";
          mode = "infrastructure";
        };
        wifi-security = {
          key-mgmt = "wpa-eap";
        };
        "802-1x" = {
          eap = "peap";
          phase2-auth = "mschapv2";
          identity = "$ENTERPRISE_1_IDENTITY";
          anonymous-identity = "$ENTERPRISE_1_ANON_IDENTITY";
          password = "$ENTERPRISE_1_PASSWORD";

          # lock RADIUS domain and use system root CAs - avoid fakes
          domain-suffix-match = "$ENTERPRISE_1_DOMAIN";
          ca-cert = caCert;
        };
      };
    };
  };
}
