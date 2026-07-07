{ self, hostName, inputs, lib, pkgs, ... }:
let
  darkFileContent = lib.strings.trim (builtins.readFile (self + /home-manager/nix-styles/is-dark));
  light-arg = if (darkFileContent == "light") then "--light" else if (hostName == "nixdesk") then "--dark" else "";
in
{
  services.hyprpaper = {
    enable = true;

    settings = {
      ipc = true;
      splash = false;
    };
  };

  home.packages = [ inputs.hyprpaper-randomizer.packages.${pkgs.stdenv.hostPlatform.system}.default ];

  systemd.user = {
    services = {

      hyprpaper = {
        Unit = {
          After = [ "graphical-session.target" ];
        };
        Service = {
          ExecStartPost = "/etc/profiles/per-user/everdro1d/bin/hyprpaper-randomizer ${light-arg}";
        };
      };

      hyprpaper-randomizer = {
        Unit = {
          Description = "Change wallpaper";
          X-SwitchMethod = "restart";
          After = [ "graphical-session.target" ];
        };
        Service = {
          Type = "oneshot";
          ExecStart = "/etc/profiles/per-user/everdro1d/bin/hyprpaper-randomizer ${light-arg}";
        };
        Install = {
          WantedBy = [ "default.target" ];
        };
      };
    };

    timers = {
      hyprpaper-randomizer = {
        Unit = {
          Description = "Run wallpaper changer every 2 minutes";
        };
        Timer = {
          OnUnitActiveSec = "2min";
          AccuracySec = "5s";
          Unit = "hyprpaper-randomizer.service";
        };
        Install = {
          WantedBy = [ "timers.target" ];
        };
      };
    };
  };
}
