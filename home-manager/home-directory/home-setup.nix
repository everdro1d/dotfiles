{ lib, ... }:

let
  home-directory = "$HOME/.nix-dotfiles/home-manager/home-directory";
in
{
  home = {
    # link files (in store)
    file = {
      # "something.smth".source = ./something.smth;
    };

    # create/link files & directories
    # note that links created using this are direct links to these files
    activation = {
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

      linkFiles = lib.hm.dag.entryAfter ["writeBoundary"] ''
        run ln -sf $VERBOSE_ARG \
            ${ home-directory }/bookmarks.txt $HOME
      '';
    };
  };
}
