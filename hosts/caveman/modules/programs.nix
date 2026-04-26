{ config, lib, pkgs, ... }:
{
  programs = {
    hyprland.enable = true;

    uwsm = {
      enable = true;
      waylandCompositors = {
        hyprland = {
          prettyName = "Hyprland";
          comment = "Hyprland compositor managed by UWSM";
          binPath = "/run/current-system/sw/bin/start-hyprland";
        };
      };
    };

    bash = {
      shellInit = ''
        # add tmux check to stop attempting opening compositor on tmux launch
        if [ -z "$TMUX" ] && uwsm check may-start; then
          exec uwsm start hyprland-uwsm.desktop
        fi
      '';

      shellAliases = {
        rebuild-flake-caveman = "$NIX_DOTFILES/utils/rebuild-caveman.sh";
      };
    };
  };
}