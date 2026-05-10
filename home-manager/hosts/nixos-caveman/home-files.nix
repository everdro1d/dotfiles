{ ... }:
{
  home.file = {
# --- --- .config/ --- ---
    ".config/hypr/hyprpaper.conf".source = ../../raw/hypr/hyprpaper.conf;

# --- --- $HOME/ --- ---
    ".vitetris".source = ../../raw/apps/.vitetris;
  };

}
