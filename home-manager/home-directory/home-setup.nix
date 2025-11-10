{ pkgs, lib, ... }:

let
  home-directory = "$HOME/.nix-dotfiles/home-manager/home-directory";

  # create wrappers for tuis that should be floating windows
  # but are should not be bound to keybinds or automated
  tetris = pkgs.writeShellScriptBin "play-tetris" ''
    pgrep -x "tetris" > /dev/null || kitty --class tetris tetris -hiscores $HOME/.tetris-highscores
  '';
in
{
  home.packages = [ tetris ];

  # use home.file."something".source = ./something | to source files

  home.activation = {
    linkDirectories = lib.hm.dag.entryAfter ["writeBoundary"] ''
      run ln -sf $VERBOSE_ARG \
          ${ home-directory }/wallpapers $HOME
    '';

    createDirectories = lib.hm.dag.entryAfter ["writeBoundary"] ''
      [[ -d "$HOME/download" ]] || run mkdir -p $HOME/download
      [[ -d "$HOME/project" ]] || run mkdir -p $HOME/project
    '';

  };
}
