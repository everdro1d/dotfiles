{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # basic util programs ---
    git
    git-filter-repo
    gh
    vim
    wget
    jq
    fzf
    bat
    zip
    unzip
    ripgrep

    # advanced utils & tools ---
    tmuxinator
    tree-sitter
    libsecret
    tailscale

    # gui tools ---
    jetbrains.idea

    # tui tools ---
    clipse #clipboard manager
    btop #fancy top
    lazygit
    bluetui #bluetooth
    bandwhich #network monitoring
    bashmount #mount ui
    xplr #file explorer

    # tui games ---

    # kitty terminal ---
    kitty
    kitty-themes

    # theme stuff ---

    # system utities ---
    home-manager

    # server type utils

    # background tools ---
    libnotify
    acpi

    # code libs ---
    libgcc
    clang
    cargo
  ];
}
