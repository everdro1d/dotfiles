{ config, lib, pkgs, ... }:
{
  hyprland.enable = true;

  git.enable = true;

  tmux.enable = true;

  neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    defaultEditor = true;
  };

  firefox = {
    enable = true;
    preferences = {
      "widget.wayland.fractional-scale.enabled" = true;
      "layout.css.devPixelsPerPx" = "1.25";
    };
  };

  uwsm = {
    enable = true;
    waylandCompositors = {
      hyprland = {
        prettyName = "Hyprland";
        comment = "Hyprland compositor managed by UWSM";
        binPath = "/run/current-system/sw/bin/Hyprland";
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

    interactiveShellInit = ''
      eval "$(fzf --bash)"

      function nvim_cd() {
        local nvim_cwd=""
        nvim "$@"
        nvim_cwd=$(cat ~/.nvim_cwd 2>/dev/null)
        if [[ -n "$nvim_cwd" && -d "$nvim_cwd" ]]; then
            cd "$nvim_cwd"
        fi
        rm -f ~/.nvim_cwd
      }
    '';

    shellAliases = {
      rebuild-flake-caveman = "~/.nix-dotfiles/utils/rebuild-caveman.sh";
      update-nvim = "nix flake update neovim-dotfiles --flake ~/.nix-dotfiles";

      "ncd" = "nvim_cd .";
      ":q" = "exit";
      "v" = "nvim";

      "lg" = "lazygit";
      "ff" = "fzf --preview=\"test -f {} && bat {} || ls -lFaG --color=always {} | cut -d':' -f2 | cut -d' ' -f2\"";

      "t" = "tmux";
      "ta" = "tmux attach -t";
      "tk" = "tmux kill-session -t";
      "tls" = "tmux list-sessions";
      "mux" = "tmuxinator";
    };
  };

  ssh = {
    startAgent = true;
  };
}
