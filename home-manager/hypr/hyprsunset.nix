{
  services.hyprsunset = {
    enable = true;
    settings = {
      max-gamma = 100;

      profile = [
        {
          time = "08:00";
          temperature = 6000;
        }
        {
          time = "16:00";
          temperature = 3000;
        }
      ];
    };

    systemdTarget = "graphical-session.target";
  };
}
