{ self, lib, ... }:
let
  darkFileContent = lib.strings.trim (builtins.readFile (self + /home-manager/nix-styles/is-dark));
  light-arg = if (darkFileContent == "light") then "--light" else "";
in
{
  wayland.windowManager.hyprland.settings = {
    "$mod" = "SUPER";

    bind = [
      "$mod, Q, exec, kitty"
      "$mod, C, killactive"
      "$mod, M, exit"

      "$mod, V, togglefloating"
      "$mod, F, fullscreen"

      "$mod SHIFT, V, exec, kitty --class clipse -e 'clipse'"
      "$mod SHIFT, N, exec, pgrep '^(notify-history)$' && pkill '^(notify-history)$' || kitty --class 'notify-history' -e notify-history"

      "$mod SHIFT, P, exec, hyprpicker -a"
      # print region
      ", Print, exec, if area=$(XCURSOR_THEME=Vimix-cursors XCURSOR_SIZE=24 slurp -d -b 00000066); then grim -g \"$area\" - | tee >(wl-copy) > ~/media/images/screenshots/sc-region-$(date +%F_%T).png && notify-send 'Screenshot Taken - Region' 'Saved to clipboard and screenshots directory.'; fi"
      # print focused window
      ''SHIFT, Print, exec, grim -g "$(hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')" - | wl-copy && wl-paste > ~/media/images/screenshots/sc-window-$(date +%F_%T).png && notify-send 'Screenshot Taken - Focused Window' 'Saved to clipboard and screenshots directory.' ''
      # print focused display
      "$mod, Print, exec, grim -o \"$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')\" - | wl-copy && wl-paste > ~/media/images/screenshots/sc-display-$(date +%F_%T).png && notify-send 'Screenshot Taken - Focused Display' 'Saved to clipboard and screenshots directory.'"
      # print all displays
      "$mod SHIFT, Print, exec, grim - | wl-copy && wl-paste > ~/media/images/screenshots/sc-all-$(date +%F_%T).png && notify-send 'Screenshot Taken - All Displays' 'Saved to clipboard and screenshots directory.'"

      "$mod, R, exec, anyrun"
      "$mod, W, exec, pgrep 'waybar' && pkill 'waybar' || waybar"
      "$mod, P, exec, wlogout-wrapper"
      "$mod, J, togglesplit"
      "$mod, B, exec, qutebrowser"

      "$mod SHIFT, period, exec, hyprpaper-randomizer --back"
      "$mod, period, exec, hyprpaper-randomizer ${light-arg}"

      "$mod, left, movefocus, l"
      "$mod, right, movefocus, r"
      "$mod, up, movefocus, u"
      "$mod, down, movefocus, d"

      "$mod, S, togglespecialworkspace, magic"
      "$mod SHIFT, S, movetoworkspace, special:magic"

      "$mod SHIFT, left, swapwindow, l"
      "$mod SHIFT, right, swapwindow, r"
      "$mod SHIFT, up, swapwindow, u"
      "$mod SHIFT, down, swapwindow, d"

    ]
    ++ (
      #workspaces
      builtins.concatLists (builtins.genList (i:
        let ws = i + 1;
        in [
        "$mod, code:1${toString i}, workspace, ${toString ws}"
        "$mod SHIFT, code:1${toString i}, movetoworkspace, ${toString ws}"
        ]
        )
      9)
    );

    bindm = [
      "$mod, mouse:272, movewindow"
      "$mod, mouse:273, resizewindow"
    ];

    bindel = [
      ",XF86AudioRaiseVolume, exec, wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
      ",XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
      ",XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
      ",XF86AudioMicMute, exec, wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
      ",XF86MonBrightnessUp, exec, brightnessctl -e4 -n2 set 5%+"
      ",XF86MonBrightnessDown, exec, brightnessctl -e4 -n2 set 5%-"
    ];

    bindl = [
      ", XF86AudioNext, exec, playerctl next"
      ", XF86AudioPause, exec, playerctl play-pause"
      ", XF86AudioPlay, exec, playerctl play-pause"
      ", XF86AudioPrev, exec, playerctl previous"
    ];
  };
}
