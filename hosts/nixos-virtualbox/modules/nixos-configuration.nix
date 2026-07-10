{ stateVersion, ... }:

{
  boot.loader = {
    timeout = 10;
    grub = {
      enable = true;
      device = "/dev/sda";
      useOSProber = true;
      default = 0;
    };
  };

  users.users.everdro1d = {
    extraGroups = [];
  };

  environment = {
    sessionVariables = {
      # machine specific session vars here
    };

    variables = {
      # machine specific vars here
    };
  };

  system.stateVersion = stateVersion;
}
