{ config, pkgs, ... }:
let
  inherit (config.nix-styles) colors;
in
{
  home.file = {
# --- --- .config/ --- ---
    ".config/qimgv/qimgv.conf".source = ../../raw/apps/qimgv/qimgv.conf;
    ".config/qimgv/theme.conf".source = pkgs.replaceVars ../../raw/apps/qimgv/theme.conf {
    };
  };
}
