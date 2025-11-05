{
  services.kanshi = {
    enable = true;
    systemdTarget = "hyprland-session.target";

    settings = [
      {
        profile = {
          name = "undocked";
          outputs = [
            {
              criteria = "eDP-1";
              scale = 1.5;
              status = "enable";
            }
          ];
        };
      }
      {
        profile = {
          name = "workspace_k ";
          outputs = [
            {
              criteria = "ViewSonic Corporation VA2855 SERIES U2W183860190";
              scale = 1.5;
            }
            {
              criteria = "Dell Inc. DELL P2319H 9KYM8L3";
              scale = 1.5;
            }
            {
              criteria = "eDP-1";
              status = "disable";
            }
          ];
        };
      }
    ];
  };
}

