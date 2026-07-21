{
  services.hyprsunset = {
    enable = true;
    settings = {
      max-gamma = 100;

      profile = [
        {
          time = "06:00";
          temperature = 6000;
        }
        {
          time = "20:00";
          temperature = 3000;
        }
      ];
    };

    systemdTarget = "graphical-session.target";
  };
}
