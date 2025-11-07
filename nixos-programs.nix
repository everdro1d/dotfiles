{ config, pkgs, ... }:
{
  hyprland.enable = true;
  git.enable = true;
  neovim.enable = true;

  firefox = {
    enable = true;
    preferences = {
      "widget.wayland.fractional-scale.enabled" = true;
    };
  };

  uwsm = {
    enable = true;
    waylandCompositors = {
      hyprland = {
        prettyName = "Hyprland";
        comment = "Hyprland compositor managed by UWSM";
        binPath = "/run/current-system/sw/bin/Hyprland";
      };
    };
  };

  bash = {
    shellInit = ''
      if uwsm check may-start && uwsm select; then
	exec uwsm start default
      fi
    '';

    shellAliases = {
      vim = "nvim";
      vi = "nvim";
      ":q" = "exit";
    };
  };
}
