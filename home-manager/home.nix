{ stateVersion, ... }:
{
  home.stateVersion = stateVersion;

  imports = [
    ./utils
    ./nix-styles

    ./apps/xplr/xplr.nix #default file explorer (NOT SET AS FILE PICKER BY DEFAULT)
  ];
}
