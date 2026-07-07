{ self, pkgs, ... }:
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

  git-dl = pkgs.writeScriptBin "git-dl" (builtins.readFile (self + /utils/git-dl.sh));
in
{
  home.packages =  [
    # wrappers
    play-tetris
    run-bashmount

    # util scripts
    git-dl
  ];
}
