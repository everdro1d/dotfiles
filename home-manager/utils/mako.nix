{ ... }:
{
  services.mako = {
    enable = true;
    settings = {
      "actionable=true" = {
        anchor = "bottom-right";
      };
      actions = true;
      anchor = "top-right";
      layer = "top";

      background-color = "#1F1F28";
      text-color = "#DDD8BB";

      border-color = "#614A82";
      border-radius = 2;

      progress-color = "#C84053";

      default-timeout = 6500;
      ignore-timeout = false;

      history = false;
      # max-history = 1000;

      icons = false; # broken, icons in kanagawa theme dont match XDG icon spec
      # icon-path = "";
      markup = true;

      margin = 10;

      width = 250;
      height = 100;
    };
  };
}
