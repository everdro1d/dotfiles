{ ... }:
{
  imports = [
    ./nix-styles
    ./terminal-emulators

    ./bandwhich.nix
    ./bat.nix
    ./btop.nix
    ./fzf.nix
    ./git.nix
    ./packages.nix
    ./tmux.nix
    ./wlogout/wlogout.nix
  ];

  options.dro1dSystems = {
    tools        = {};
    packages     = {};
  };
}
