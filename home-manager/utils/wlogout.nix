{ config, pkgs, ... }:
let
  wlogout-wrapper = pkgs.writeShellScriptBin "wlogout-wrapper" ''
    pgrep -x "wlogout" >/dev/null || exec ${pkgs.wlogout}/bin/wlogout --buttons-per-row 6 -c 0 -r 0 -L 60 -R 60 -T 250 -B 200 -p layer-shell -s -n
  '';
in
{
  home.packages = [ wlogout-wrapper ];

  programs.wlogout = {
    enable = true;

    layout = [
      {
        label = "lock";
        action = "loginctl lock-session";
        text = "Lock";
        keybind = "l";
        height = 1;
      }
      {
        label = "logout";
        action = "loginctl terminate-user $USER";
        text = "Logout";
        keybind = "e";
        height = 1;
      }
      {
        label = "suspend";
        action = "systemctl suspend";
        text = "Sleep";
        keybind = "s";
        height = 1;
      }
      {
        label = "hibernate";
        action = "systemctl hibernate";
        text = "Hibernate";
        keybind = "h";
        height = 1;
      }
      {
        label = "shutdown";
        action = "systemctl poweroff";
        text = "Shutdown";
        keybind = "p";
        height = 1;
      }
      {
        label = "reboot";
        action = "systemctl reboot";
        text = "Reboot";
        keybind = "r";
        height = 1;
      }
    ];

    style = let
      inherit (config.nix-styles) colors;

      # icons are colored in image, so separate by directory
      # add theme name if using more than one theme for each mode
      dir = if (config.nix-styles.isDark) then "dark" else "light";

      # kanagawa-wave bg color and black color are highly similar, use color8 for contrast when dark
      bg = if (config.nix-styles.isDark) then colors.inner.rgb.color8 else colors.inner.rgb.background;
    in ''
      @define-color foreground ${colors.hex.foreground};
      @define-color background rgba(${bg},0.8);
      @define-color background-darker rgba(${colors.inner.rgb.color0},0.8);
      @define-color background-lighter rgba(${bg},0.7);
      @define-color background-selected rgba(${colors.inner.rgb.selection-background},0.9);

      window {
        font-family: "JetBrains Mono Nerd Font", monospace;
        font-size: 24;
        color: @foreground;
        background-color: @background-darker;
      }

      button {
        color: @foreground;

        background-repeat: no-repeat;
        background-position: center;
        background-size: 50%;
        background-color: @background;

        margin: 2px;
        padding-top: 100px;
        padding-bottom: 50px;

        min-width: 150px;

        border: none;
        border-radius: 20px 20px 20px 20px;

        box-shadow: none;
        text-shadow: none;

        transition: background-color 0.2s ease-in-out;
      }

      button:hover {
        background-color: @background-lighter;
        outline-style: none;
      }

      button:focus, button:active {
      	background-color: @background-selected;
      	outline-style: none;
      }

      #lock {
          background-image: image(url("/home/everdro1d/.nix-dotfiles/home-manager/raw/utils/wlogout/icons/${dir}/lock.png"));
      }

      #logout {
          background-image: image(url("/home/everdro1d/.nix-dotfiles/home-manager/raw/utils/wlogout/icons/${dir}/logout.png"));
      }

      #suspend {
          background-image: image(url("/home/everdro1d/.nix-dotfiles/home-manager/raw/utils/wlogout/icons/${dir}/suspend.png"));
      }

      #hibernate {
          background-image: image(url("/home/everdro1d/.nix-dotfiles/home-manager/raw/utils/wlogout/icons/${dir}/hibernate.png"));
      }

      #shutdown {
          background-image: image(url("/home/everdro1d/.nix-dotfiles/home-manager/raw/utils/wlogout/icons/${dir}/shutdown.png"));
      }

      #reboot {
          background-image: image(url("/home/everdro1d/.nix-dotfiles/home-manager/raw/utils/wlogout/icons/${dir}/reboot.png"));
      }
    '';
  };
}
