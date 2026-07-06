{ ... }:
{
  services = {
    gnome = {
      gnome-keyring.enable = true;
      gcr-ssh-agent.enable = false;
    };

    # set host specific options
    tailscale = {
      useRoutingFeatures = "client";
    };
  };
}
