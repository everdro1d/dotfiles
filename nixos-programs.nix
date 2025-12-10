{ config, lib, pkgs, ... }:
{
  hyprland.enable = true;

  git.enable = true;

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
      if uwsm check may-start && uwsm select; then
        exec uwsm start default
      fi
    '';

    interactiveShellInit = ''
      function nvim_cd() {
        local nvim_cwd=""
        nvim "$@"
        nvim_cwd=$(cat ~/.nvim_cwd 2>/dev/null)
        if [[ -n "$nvim_cwd" && -d "$nvim_cwd" ]]; then
            cd "$nvim_cwd"
        fi
        rm -f ~/.nvim_cwd
      }

      eval "$(fzf --bash)"
    '';

    shellAliases = {
      rebuild-flake-caveman = "~/.nix-dotfiles/utils/rebuild-caveman.sh";
      update-nvim = "nix flake update neovim-dotfiles --flake ~/.nix-dotfiles";

      "ncd" = "nvim_cd .";
      ":q" = "exit";
      "lg" = "lazygit";
      "ff" = "fzf --preview=\"test -f {} && bat {} || ls -lFaG --color=always {} | cut -d':' -f2 | cut -d' ' -f2\"";
    };
  };

  ssh = {
    startAgent = true;
  };
}
