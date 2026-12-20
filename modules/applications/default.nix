{
  imports = [
    ./anyrun
    ./jetbrains
    ./qimgv
    ./qutebrowser
    ./waybar
    ./xplr

    ./firefox.nix
    ./gazelle.nix
    ./localsend.nix
    ./neovim.nix
    ./notify-history-tui.nix
    ./proton-pass.nix
    ./steam.nix
    ./synology-drive.nix
  ];

  options.dro1dSystems.applications = {};
}
