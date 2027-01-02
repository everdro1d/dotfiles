{ config, lib, ... }:
let
  inherit (lib) mkIf mkEnableOption mkDefault;

  defTrue = mkDefault true;

  cfg = config.dro1dSystems.profiles.dev;
in
{
  options.dro1dSystems.profiles.dev.enable =
    mkEnableOption "Enable the dev profile (default tools etc).";

  config = mkIf cfg.enable {
    dro1dSystems = {
      applications = {
        neovim.enable = defTrue;
        jetbrains.idea.enable = defTrue;
      };

      tools = {
        tmux.enable = defTrue;
        git = {
          enable = defTrue;
          tui.lazygit.enable = defTrue;
          cli.github.enable = defTrue;
        };
      };

      packages = {
        jq.enable = defTrue;
        just.enable = defTrue;
      };

      # libraries.java.enable = defTrue;
    };
  };
}
