{ self, lib, ... }:

let
  home-directory = "${self}/home-manager/home-directory";
in
{
  home = {
    # link files (in store)
    file = {
      # "something.smth".source = ./something.smth;
    };

    # create/link files & directories
    activation = {
      createDirectories = lib.hm.dag.entryAfter ["writeBoundary"] ''
        [[ -d "$HOME/cloud" ]] || run mkdir -p $HOME/cloud
        [[ -d "$HOME/download" ]] || run mkdir -p $HOME/download
        [[ -d "$HOME/project" ]] || run mkdir -p $HOME/project
        [[ -d "$HOME/music" ]] || run mkdir -p $HOME/music
        [[ -d "$HOME/wallpapers" ]] || run mkdir -p $HOME/wallpapers
      '';

      linkDirectories = lib.hm.dag.entryAfter ["writeBoundary"] ''
        run ln -sf $VERBOSE_ARG \
            ${ home-directory }/backup-wallpapers $HOME/wallpapers
      '';

      # direct link for bookmarks - live update to dotfiles
      linkFiles = lib.hm.dag.entryAfter ["writeBoundary"] ''
        run ln -sf $VERBOSE_ARG \
            $NIX_DOTFILES/home-manager/home-directory/qute-config/bookmarks/urls \
            $HOME/.config/qutebrowser/bookmarks/urls

        run ln -sf $VERBOSE_ARG \
            $NIX_DOTFILES/home-manager/home-directory/qute-config/quickmarks \
            $HOME/.config/qutebrowser/quickmarks
      '';
    };
  };
}
