{ pkgs, ... }:
with pkgs; [
  # basic util programs ---
  git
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
  yt-dlp
  tmuxinator

  # gui tools ---
  qimgv # img
  vlc # video
  spotify
  protonvpn-gui
  qutebrowser
  vivaldi
  synology-drive-client

  # tui tools ---
  clipse
  btop
  lazygit
  bluetui
  bandwhich
  tplay
  bashmount

  # tui games ---
  vitetris

  # kitty terminal ---
  kitty
  kitty-themes

  # theme stuff ---
  kanagawa-gtk-theme
  kanagawa-icon-theme
  vimix-cursors

  # system utities ---
  home-manager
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

  # server type utils

  # background tools ---
  libnotify
  pipewire
  wireplumber
  brightnessctl
  playerctl
  pamixer
  wl-clipboard
  imagemagick

  # not so background tools ---
  nwg-look
  cifs-utils

  # code libs ---
  libgcc
  clang
  cargo
]
