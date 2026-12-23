{ ... }:
{
  imports = [
    ./hyprdynamicmonitors
    ./nix-styles
    ./terminal-emulators

    ./bandwhich.nix
    ./bat.nix
    ./btop.nix
    ./clipse.nix
    ./fzf.nix
    ./git.nix
    ./hyprlock.nix
    ./packages.nix
    ./tmux.nix
    ./wlogout/wlogout.nix
    ./zoxide.nix
  ];

  options.dro1dSystems = {
    tools        = {};
    packages     = {};
  };
}
