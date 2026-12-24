# Setup Guide:
## Need:
- `/etc/nixos/nix-secrets` (chown by main/admin user and chmod 700 or 770)
- `/dev/shm/backup.txt` (or master.txt - ensure update identityPaths)
- `/var/lib/nix-secrets/identities.txt` (should autogen on first rebuild)

## Ensure Exists:
- nix-secrets at `/etc/nixos/nix-secrets`
  - add host key to recipient aliases
  - update the input to update recipient lists
  - rekey (ensure backup/master key exists when setting up a new host)
  - `sudo nix-secrets rekey -a -F $FLAKE` (shouldn't need this but: `-i /dev/shm/master.txt`)
  - rm the master key (/dev/shm/ is stored in memory not disk)
  - commit & update input in dotfiles

## Rebuild

## Login to:
- Proton Pass (gui & cli)
    - pass-cli settings set default-vault --vault-name VAULT_NAME
- Proton VPN
- Synology Drive
- Tailscale

## Follow-up:
- Init hyprpaper-randomizer cache(s)
