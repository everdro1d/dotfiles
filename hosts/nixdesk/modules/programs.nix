{ ... }:
{
  programs = {
    firefox = {
      enable = true;
      preferences = {
        "widget.wayland.fractional-scale.enabled" = true;
        "layout.css.devPixelsPerPx" = "1.0";
      };
    };

    bash = {
      shellAliases = {
        rebuild-flake = "sudo nixos-rebuild switch --flake $NIX_DOTFILES/#nixdesk";
      };
    };
  };
}
