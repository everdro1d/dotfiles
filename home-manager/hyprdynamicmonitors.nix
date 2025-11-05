{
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
