{ config, pkgs, ... }:
let
  inherit (config.nix-styles) colors;
in
{
  home.file = {
# --- --- .config/ --- ---
    ".config/qimgv/qimgv.conf".source = ../../raw/apps/qimgv/qimgv.conf;
    ".config/qimgv/theme.conf".source = pkgs.replaceVars ../../raw/apps/qimgv/theme.conf {
      foreground = colors.hex.foreground;
      background = colors.hex.background;
      inactive-tab-background = colors.hex.inactive-tab-background;
      color8 = colors.hex.color8;
      color13 = colors.hex.color13;
    };
    ".config/OpenTabletDriver/Presets/huion.json".source = ../../raw/utils/opentabletpresets/huion-nixdesk.json;

# --- --- $HOME/ --- ---
    ".vitetris".source = ../../raw/apps/.vitetris;
  };

}
