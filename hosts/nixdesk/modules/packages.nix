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
    qutebrowser
    synology-drive-client

    # tui games ---
    vitetris

    # theme stuff ---
    kanagawa-gtk-theme
    kanagawa-icon-theme
    vimix-cursors

    # system utities ---
    mako
    wlogout
    anyrun
    waybar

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
    brightnessctl
    playerctl
    pamixer
    wl-clipboard
    imagemagick
    grim
    slurp
    xdg-desktop-portal-termfilechooser

    # not so background tools ---
    nwg-look
    cifs-utils
  ];
}
