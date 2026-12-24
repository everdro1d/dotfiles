{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption mkDefault;

  cfg = config.dro1dSystems.profiles.dev;
in
{
  options.dro1dSystems.profiles.dev.enable = mkEnableOption "Enable the dev profile (default tools etc).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      applications = {
        neovim.enable = mkDefault true;
        jetbrains.idea.enable = mkDefault true;
      };

      tools = {
        tmux.enable = mkDefault true;
        git = {
          enable = mkDefault true;
          tui.lazygit.enable = mkDefault true;
          cli.github.enable = mkDefault true;
        };
      };

      packages = {
        jq.enable = mkDefault true;
      };

      # libraries.java.enable = mkDefault true;
    };
  };
}
