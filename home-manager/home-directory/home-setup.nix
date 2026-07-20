{ self, lib, ... }:
{
  home = {
    activation = {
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
