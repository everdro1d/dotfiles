{ config, lib, ... }:
let
  inherit (lib) mkIf mapAttrs mkEnableOption;

  cfg = config.dro1dSystems.tools.zoxide;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.tools.zoxide.enable = mkEnableOption "Enable zoxide.";

  config = mkIf cfg.enable {
    programs.zoxide = {
      enable = true;
    };

    environment.sessionVariables = {
      _ZO_EXCLUDE_DIRS = "$HOME:$HOME/cloud/server/*:/nix/store/*";
      _ZO_RESOLVE_SYMLINKS = 1;
    };

    home-manager.users = mapAttrs (username: u: {
      programs.zoxide = {
        enable = true;

        options = [
          "--cmd cd"
        ];
      };
    }) users;
  };
}
