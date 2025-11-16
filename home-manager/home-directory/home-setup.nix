{ lib, ... }:

let
  home-directory = "$HOME/.nix-dotfiles/home-manager/home-directory";
in
{
  # use home.file."something".source = ./something | to source files

  home.activation = {

    createDirectories = lib.hm.dag.entryAfter ["writeBoundary"] ''
      [[ -d "$HOME/download" ]] || run mkdir -p $HOME/download
      [[ -d "$HOME/project" ]] || run mkdir -p $HOME/project
      [[ -d "$HOME/music" ]] || run mkdir -p $HOME/music
      [[ -d "$HOME/wallpapers" ]] || run mkdir -p $HOME/wallpapers
    '';

    linkDirectories = lib.hm.dag.entryAfter ["writeBoundary"] ''
      run ln -sf $VERBOSE_ARG \
          ${ home-directory }/backup-wallpapers $HOME/wallpapers
    '';
  };
}
