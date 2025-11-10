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

  wl-clipboard
  clipse

  brightnessctl
  pamixer
  btop
  bluetui
  bandwhich

  kitty
  kitty-themes

  kanagawa-gtk-theme
  kanagawa-icon-theme

  mako
  libnotify

  pipewire
  wireplumber

  home-manager

  hyprpicker
  hyprpaper
  hyprpolkitagent
  waybar
  wlogout

  anyrun

  imagemagick
  nwg-look
  cifs-utils

  libgcc
  clang
  cargo
]
