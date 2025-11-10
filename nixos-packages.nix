{ pkgs, ... }:
with pkgs; [
  # basic util programs ---
  git
  gh
  vim
  wget
  jq
  fzf
  zip
  unzip

  # gui tools ---
  vpv

  # tui tools ---
  clipse
  btop
  lazygit
  bluetui
  bandwhich
  tplay

  # tui games ---
  vitetris

  # kitty terminal ---
  kitty
  kitty-themes

  # theme stuff ---
  kanagawa-gtk-theme
  kanagawa-icon-theme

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

  # background tools ---
  libnotify
  pipewire
  wireplumber
  brightnessctl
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
