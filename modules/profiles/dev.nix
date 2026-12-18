{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption;

  cfg = config.dro1dSystems.profiles.dev;
in
{
  options.dro1dSystems.profiles.dev.enable = mkEnableOption "Enable the dev profile (default tools etc).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      applications = {
        neovim.enable = true;
        jetbrains.idea.enable = true;
      };

      tools = {
        tmux.enable = true;
        git = {
          enable = true;
          tui.lazygit.enable = true;
          cli.github.enable = true;
        };
      };

      packages = {
        jq.enable = true;
      };

      # libraries.java.enable = true;
    };
  };
}
