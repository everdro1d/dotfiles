{ ... }:
{
  programs = {
    hyprland.enable = true;

    localsend.enable = true;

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
          exec uwsm start hyprland.desktop
        fi
      '';

      shellAliases = {
        rebuild-flake-caveman = "sudo nixos-rebuild switch --flake $HOME/.nix-dotfiles/#nixos-caveman";
      };
    };
  };
}
