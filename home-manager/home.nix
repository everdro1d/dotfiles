{ pkgs, inputs, ... }:
{
  home = {
    stateVersion = "25.05";
  };

  imports = [
    ./utils/tmux.nix
    ./utils/systemd.nix
    ./utils/git.nix
    ./utils/fzf.nix
    ./utils/bat.nix
    ./utils/btop.nix
  ];
}
