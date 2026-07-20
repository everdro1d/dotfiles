{ stateVersion, ... }:
{
  home.stateVersion = stateVersion;

  imports = [
    ./utils

    ./apps/xplr/xplr.nix #default file explorer (NOT SET AS FILE PICKER BY DEFAULT)
  ];
}
