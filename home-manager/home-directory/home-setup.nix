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
        dirs=(
          "$HOME/cloud"
          "$HOME/cloud/server"
          "$HOME/cloud/server/images"
          "$HOME/cloud/server/swap"

          "$HOME/download"
          "$HOME/project"
          "$HOME/games"

          "$HOME/media"
          "$HOME/media/images"
          "$HOME/media/images/screenshots"
          "$HOME/media/images/wallpapers"

          "$HOME/media/music"
          "$HOME/media/videos"
        )

        for dir in "''${dirs[@]}"; do
          [[ -d "$dir" ]] || run mkdir -p "$dir"
        done
      '';

      linkDirectories = lib.hm.dag.entryAfter ["writeBoundary"] ''
        run ln -sfn $VERBOSE_ARG \
            ${ home-directory }/backup-wallpapers \
            $HOME/media/images/wallpapers/backup

        run ln -sfn $VERBOSE_ARG \
            $HOME/cloud/server/images \
            $HOME/media/images/cloud

        run ln -sfn $VERBOSE_ARG \
            $HOME/cloud/server/images/Wallpapers/*/ \
            $HOME/media/images/wallpapers/
      '';

      # direct link for local bookmarks - live update to dotfiles
      linkFiles = lib.hm.dag.entryAfter ["writeBoundary"] ''
        # ensure dirs exsist before attempting ln
        run mkdir -p $HOME/.config/qutebrowser/bookmarks/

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
