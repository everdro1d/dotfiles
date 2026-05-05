{ self, inputs, pkgs, ... }:
let
  # --- wrappers for tuis that should be floating windows ---
  # but should not be bound to keybinds or automated
  # games = play- | tools = run-

  play-tetris = pkgs.writeShellScriptBin "play-tetris" ''
    pgrep -x "tetris" > /dev/null || kitty --class tetris tetris -hiscores $HOME/.tetris-highscores
  '';

  run-bashmount = pkgs.writeShellScriptBin "run-bashmount" ''
    pgrep -x "bashmount" > /dev/null || kitty --class bashmount bashmount
  '';

  # --- util scripts that should be available in userspace ---

  battery-notifier = pkgs.writeScriptBin "battery-notifier" (builtins.readFile (self + /utils/battery-notifier));

  ac-adapter-monitor = pkgs.writeScriptBin "ac-adapter-monitor" (builtins.readFile (self + /utils/ac-adapter-monitor));

in
{
  home.packages =  [
    # wrappers
    play-tetris
    run-bashmount

    # util scripts
    battery-notifier
    ac-adapter-monitor

    # flake inputs - packages not included in configuration files
    inputs.gazelle.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.hyprpaper-randomizer.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
