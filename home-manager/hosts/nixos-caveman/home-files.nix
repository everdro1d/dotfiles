{ ... }:
{
  home.file = {
# --- --- .config/ --- ---
    ".config/hypr/hyprpaper.conf".source = ../../raw/hypr/hyprpaper.conf;

    ".config/qimgv/qimgv.conf".source = ../../raw/apps/qimgv/qimgv.conf;
    ".config/qimgv/theme.conf".source = ../../raw/apps/qimgv/theme.conf;

# --- --- $HOME/ --- ---
    ".vitetris".source = ../../raw/apps/.vitetris;
  };

}
