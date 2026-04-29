{ pkgs, inputs, ... }:
let
  # create wrappers for tuis that should be floating windows
  # but are should not be bound to keybinds or automated
  # games = play- | tools = run-
  play-tetris = pkgs.writeShellScriptBin "play-tetris" ''
    pgrep -x "tetris" > /dev/null || kitty --class tetris tetris -hiscores $HOME/.tetris-highscores
  '';

  run-bashmount = pkgs.writeShellScriptBin "run-bashmount" ''
    pgrep -x "bashmount" > /dev/null || kitty --class bashmount bashmount
  '';

  battery-notifier = pkgs.writeScriptBin "battery-notifier" (builtins.readFile ../../../utils/battery-notifier);

in
{
  home = {
    stateVersion = "25.05";

    packages =  [
      play-tetris
      run-bashmount
      battery-notifier

      inputs.hyprdynamicmonitors.packages.${pkgs.system}.default
      inputs.gazelle.packages.${pkgs.system}.default
      inputs.hyprpaper-randomizer.packages.${pkgs.system}.default
    ];
  };

  imports = [
    ./home-programs.nix
    ../../home-directory/home-setup.nix

    ../../hypr/hypr.nix
    ../../hypr/hyprdynamicmonitors.nix
    ../../hypr/hyprlock.nix
    ../../hypr/hypridle.nix
    ../../hypr/hyprsunset.nix

    ../../apps/waybar.nix
    ../../apps/anyrun.nix
    ../../apps/qutebrowser.nix

    ./systemd.nix
    ../../utils/mako.nix
    ../../utils/wlogout.nix
  ];

  home.file.".config/hypr/hyprpaper.conf".source = ../../raw/hypr/hyprpaper.conf;
  home.file.".vitetris".source = ../../raw/apps/.vitetris;

  gtk = {
    enable = true;

    colorScheme = "dark";

    cursorTheme = {
      package = pkgs.vimix-cursors;
      name = "Vimix-cursors";
      size = 20;
    };

    theme = {
      package = pkgs.kanagawa-gtk-theme;
      name = "Kanagawa-B";
    };

    iconTheme = {
      package = pkgs.kanagawa-icon-theme;
      name = "oomox-Kanagawa";
    };

    font = {
      name = "JetBrains Mono Nerd Font";
      size = 12;
    };
  };
}
