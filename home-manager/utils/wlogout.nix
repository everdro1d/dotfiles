{ pkgs, ... }:
let
  wlogout-wrapper = pkgs.writeShellScriptBin "wlogout-wrapper" ''
    pgrep -x "wlogout" >/dev/null || exec ${pkgs.wlogout}/bin/wlogout --buttons-per-row 6 -c 0 -r 0 -L 60 -R 60 -T 250 -B 200 -p layer-shell -s -n
  '';
in
{
  home.packages = [ wlogout-wrapper ];

  programs.wlogout = {
    enable = true;

    layout = [
      {
        label = "lock";
        action = "loginctl lock-session";
        text = "Lock";
        keybind = "l";
        height = 1;
      }
      {
        label = "logout";
        action = "loginctl terminate-user $USER";
        text = "Logout";
        keybind = "e";
        height = 1;
      }
      {
        label = "suspend";
        action = "systemctl suspend";
        text = "Sleep";
        keybind = "s";
        height = 1;
      }
      {
        label = "hibernate";
        action = "systemctl hibernate";
        text = "Hibernate";
        keybind = "h";
        height = 1;
      }
      {
        label = "shutdown";
        action = "systemctl poweroff";
        text = "Shutdown";
        keybind = "p";
        height = 1;
      }
      {
        label = "reboot";
        action = "systemctl reboot";
        text = "Reboot";
        keybind = "r";
        height = 1;
      }
    ];

    style = builtins.readFile ./../raw/utils/wlogout/wlogout.css;
  };
}
