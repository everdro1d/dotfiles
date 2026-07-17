{ lib, pkgs, ... }:
{
  programs = {
    git.enable = true;

    tmux.enable = true;

    neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
      defaultEditor = true;
    };

    bash = {
      interactiveShellInit = ''
        eval "$(fzf --bash)"

        nvim_cd() {
          local tmp_file="''${XDG_RUNTIME_DIR:-/tmp}/nvim_cwd_''${USER}"
          local nvim_cwd=""

          nvim "$@"

          if [ -f "$tmp_file" ]; then
            nvim_cwd=$(cat "$tmp_file" 2>/dev/null)
            if [ -n "$nvim_cwd" ] && [ -d "$nvim_cwd" ]; then
              cd "$nvim_cwd"
            fi
            rm -f "$tmp_file"
          fi
        }
      '';

      shellAliases = {
        update-nvim = "nix flake update neovim-dotfiles --flake $NIX_DOTFILES";

        # use nvim git tools from cli
        neogit = "nvim -c Neogit";
        codediff = "nvim -c CodeDiff";

        "cl" = "clipse -a";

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
      startAgent = lib.mkDefault true;
    };

    java = { # setup jdk path to /run/current-system/sw/lib/openjdk
      enable = true;
      package = pkgs.jdk21;
    };

    nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep-since 4d --keep 3";
      };
      flake = "$NIX_DOTFILES"; # ensure set in host config
    };
  };
}
