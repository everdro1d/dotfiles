{ config, ... }:
{
  programs = {

    gazelle = {
      enable = true;

      settings = {
        theme = "catppuccin-mocha";
      };
    };

  };

  xdg = {
    configFile."uwsm/env".source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
  };
}
