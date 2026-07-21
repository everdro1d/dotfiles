{ inputs, pkgs, ... }:
{
  home.packages = [
    inputs.hyprdynamicmonitors.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.hyprpaper-randomizer.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  home.hyprdynamicmonitors = {
    enable = true;

    # Or use a configuration file
    configFile = ./monitors/config.toml;

    extraFiles = {
      "hyprdynamicmonitors/hyprconfigs" = ./monitors/hyprconfigs;
    };

    systemdTarget = "graphical-session.target";

    extraFlags = [ "--debug" ];

    serviceOptions = {
      # Add custom systemd service options here
    };
  };
}
