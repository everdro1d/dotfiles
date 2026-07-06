{ pkgs, ... }:
{
  programs = {
    dconf.enable = true;

    hyprland.enable = true;

    firefox = {
      enable = true;
      preferences = {
        "widget.wayland.fractional-scale.enabled" = true;
        "layout.css.devPixelsPerPx" = "1.0";
      };
    };

    steam = {
      enable = true;
      remotePlay.openFirewall = true; # allow remoteplay through firewall
      localNetworkGameTransfers.openFirewall = true; # allow quick downloading of games over LAN
      extest.enable = true; # wayland steam input
    };

    localsend.enable = true;

    uwsm = {
      enable = true;
      waylandCompositors = {
        hyprland = {
          prettyName = "Hyprland";
          comment = "Hyprland compositor managed by UWSM";
          binPath = "${pkgs.hyprdynamicmonitors}/bin/hyprdynamicmonitors prepare && /run/current-system/sw/bin/start-hyprland";
        };
      };
    };

    bash = {
      shellInit = ''
        # add tmux check to stop attempting opening compositor on tmux launch
        if [ -z "$TMUX" ] && uwsm check may-start; then
          exec uwsm start hyprland.desktop
        fi
      '';

      shellAliases = {
        rebuild-flake = "sudo nixos-rebuild switch --flake $NIX_DOTFILES/#nixdesk";
      };
    };
  };
}
