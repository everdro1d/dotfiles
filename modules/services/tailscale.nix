{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption mapAttrs;
  cfg = config.dro1dSystems.services.tailscale;
  users = config.dro1dSystems.system.users.users;

  inherit (inputs.nix-secrets.private) certs;
in
{
  options.dro1dSystems.services.tailscale.enable = mkEnableOption "Tailscale enable & setup";

  config = mkIf cfg.enable {

    # install globally to utilize taildrop
    environment = {
      systemPackages = with pkgs; [
        tailscale
      ];

      shellAliases = {
        "tsend" = "tailscale file cp";
        "tget" = "tailscale file get";
      };
    };

    # see https://wiki.nixos.org/wiki/Tailscale
    services.tailscale = {
      enable = true;
      useRoutingFeatures = "client";
      extraSetFlags = [
        "--accept-routes"
      ];
    };

    networking = {
      # since override is enabled dont set these statically
      # nameservers = [ "100.100.100.100" "fd7a:115c:a1e0::53" ];
      # search = [ "axolotl-beardie.ts.net" ];

      firewall = {
        trustedInterfaces = [ config.services.tailscale.interfaceName ];

        # allows direct P2P conn.
        allowedUDPPorts = [ config.services.tailscale.port ];
      };

      networkmanager.dispatcherScripts = mkIf config.dro1dSystems.services.proton-vpn.enable [
        {
          source = pkgs.writeText "proton-tailscale-toggle" ''
            INTERFACE="$1"
            ACTION="$2"

            if [ "$INTERFACE" = "proton0" ]; then
              case "$ACTION" in
                up)
                  ${pkgs.tailscale}/bin/tailscale down
                  ${pkgs.systemd}/bin/resolvectl flush-caches
                  ;;
                down)
                  ${pkgs.tailscale}/bin/tailscale up
                  ${pkgs.systemd}/bin/resolvectl flush-caches
                  ;;
              esac
            fi
          '';
          type = "basic";
        }
      ];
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

    # trust the internal root certificates
    security.pki.certificateFiles = [ certs.root.path ];

    home-manager.users = mapAttrs (_username: _u: { lib, pkgs, ... }: {
      home.activation.importNssCerts = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        NSSDB="$HOME/.pki/nssdb"
        CERTUTIL="${pkgs.nssTools}/bin/certutil"

        mkdir -p "$NSSDB"
        if [ ! -f "$NSSDB/cert9.db" ]; then
          run "$CERTUTIL" -d "sql:$NSSDB" -N --empty-password
        fi

        ${lib.concatMapStringsSep "\n" (cert: ''
          CERT_NAME="nixos-$(basename "${cert}")"
          # Delete existing entry first so updates are idempotent
          "$CERTUTIL" -d "sql:$NSSDB" -D -n "$CERT_NAME" 2>/dev/null || true
          run "$CERTUTIL" -d "sql:$NSSDB" -A -t "C,," -n "$CERT_NAME" -i "${cert}"
        '') [ certs.root.path ]}
      '';
    }) users;
  };
}
