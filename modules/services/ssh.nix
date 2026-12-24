{ config, lib, ... }:
let
  inherit (lib) mkIf mkOption types mkEnableOption mapAttrs optionalAttrs;
  cfg = config.dro1dSystems.services.ssh;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.services.ssh = mkOption {
    type = types.submodule ({ ... }: {
      options = {
        enable = mkEnableOption "Enable ssh.";

        allowGlobal = mkOption {
          type = types.bool;
          default = false;
          description = "Open firewall on port 22 for all connections. Either this or Tailscale must be enabled.";
        };

        startWhenNeeded = mkOption {
          type = types.bool;
          default = true;
          description = "Only activate the agent when it is called upon.";
        };

        whitelistedInterface = mkOption {
          type = with types; nullOr str;
          default = null;
          description = "Optionally define an interface to whitelist for connecting.";
        };

        autoGenerateKey = mkOption {
          type = types.bool;
          default = true;
          description = "Generate an ed25519 ssh key for the user if no such key exists yet.";
        };

      };
    });
    default = {};
    description = "Configure ssh.";
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = !(cfg.allowGlobal && cfg.whitelistedInterface != null);
        message = "SSH Module Error: Host '${config.networking.hostName}': 'allowGlobal' and 'whitelistedInterface' are mutually exclusive.";
      }
      {
        assertion = cfg.allowGlobal || config.services.tailscale.enable || (cfg.whitelistedInterface != null);
        message = "SSH Module Error: Host '${config.networking.hostName}' must have one of: 'allowGlobal' set as true, 'whitelistedInterface' set, or have Tailscale enabled; to configure firewall access.";
      }
    ];

    services.openssh = {
      enable = true;
      openFirewall = cfg.allowGlobal;

      # pair with programs.ssh.startAgent
      startWhenNeeded = cfg.startWhenNeeded;

      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;

        PermitRootLogin = if config.dro1dSystems.system.users.root.allowRemoteLogin then "yes" else "no";
        MaxAuthTries = 3;

        AllowAgentForwarding = "no";
        X11Forwarding = false;
      };
    };

    programs.ssh.startAgent = !cfg.startWhenNeeded;

    networking.firewall.interfaces = optionalAttrs (config.services.tailscale.enable) {
      "${config.services.tailscale.interfaceName}".allowedTCPPorts = [ 22 ];
    } // optionalAttrs (cfg.whitelistedInterface != null) {
      "${cfg.whitelistedInterface}".allowedTCPPorts = [ 22 ];
    };

    home-manager.users = mapAttrs (username: u: { lib, pkgs, ... }: {
      home.activation = {
        createSshSocketDir = lib.hm.dag.entryAfter ["writeBoundary"] ''
          run mkdir -p "$HOME/.ssh/sockets"
        '';

        generateSshKey = mkIf cfg.autoGenerateKey (lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          if [ ! -f "$HOME/.ssh/id_ed25519" ]; then
            mkdir -p "$HOME/.ssh"
            chmod 700 "$HOME/.ssh"
            ${pkgs.openssh}/bin/ssh-keygen -t ed25519 -N "" -C "${username}@${config.networking.hostName}" -f "$HOME/.ssh/id_ed25519"
          fi
        '');
      };

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;

        settings."*" = {
          identitiesOnly = true;
          ForwardAgent = false;

          ServerAliveInterval = 60;
          ServerAliveCountMax = 3;

          HashKnownHosts = false;
          UserKnownHostsFile = "~/.ssh/known_hosts";

          ControlMaster = "auto";
          ControlPath = "~/.ssh/sockets/%r@%h:%p";
          ControlPersist = "10m";

          AddKeysToAgent = "yes";
        };
      };
    }) users;
  };
}
