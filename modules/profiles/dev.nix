{ config, lib, pkgs, ... }:
let
  inherit (lib) mkIf mkOption mkEnableOption;

  cfg = config.dro1dSystems.profiles.dev;
in
{
  options.dro1dSystems.profiles.dev = mkOption {
    enable = mkEnableOption "Enable the dev profile (default tools etc).";
  };

  config = mkIf cfg.enable {
    dro1dSystems = {
      applications = {
        neovim.enable = true;
        jetbrains.idea.enable = true;
      };

      tools = {
        tmux.enable = true;
        git.enable = true;
      };

      # libraries.java.enable = true;
    };
  };
}
