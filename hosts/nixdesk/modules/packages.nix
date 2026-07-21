{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # games
    prismlauncher

    # advanced utils & tools ---
    yt-dlp
    proton-pass-cli

    # tui tools ---
    wiremix # requires pipewire

    # gui tools ---
    qimgv # img
    vlc # video
    spotify
    proton-vpn
    proton-pass
    synology-drive-client

    # tui games ---
    vitetris

    # theme stuff ---
    kanagawa-gtk-theme
    kanagawa-icon-theme
    vimix-cursors

    # hyprland additions ---
    hyprpicker
    hyprpaper
    hyprpolkitagent
    hypridle
    hyprlock
    hyprsunset

    # background tools ---
    uwsm
    pipewire
    wireplumber
    playerctl
    wl-clipboard
    imagemagick
    grim
    slurp

    # not so background tools ---
    nwg-look
    cifs-utils
  ];
}
