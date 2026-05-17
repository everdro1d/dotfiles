{ ... }:

{
  wayland.windowManager.hyprland.settings = {
    layerrule = [
      "ignore_alpha 0,match:namespace waybar"

      "blur on,match:namespace wlogout"
      "blur on,match:namespace wlogout-wrapper"
      "blur on,match:namespace logout_dialog"
    ];

    windowrule = let
      winSize = {
        # Calculate floating window size based on terminal cell sizing
        # in reference to another window.
        # 1. Pick a window size and launch
        # 2. Note window size and current cell size
        # 3. Resize window and note down new cell size
        # 4. Scale each input x, y based on original and target values
        #
        # X = x * (A1 / B1) | 50 * (622 / 66) ~= 472
        # Y = y * (A2 / B2) | 25 * (652 / 30) ~= 542
        #
        # Where:
        #   A1, A2 = reference window size
        #   B1, B2 = reference cell size
        #   x, y   = new cell size
        #   X, Y   = new window size
        extraSmall = "472 542";
        small = "622 652";
        medium = "922 652";
        large = "1125 685";
        downscaleFullscreen = "1280 800";
        fullscreen = "1920 1200";
        upscaleFullscreen = "3840 2400";
      };
    in [
      # disallow maximize requests from applications
      "match:class .*, suppress_event maximize"

      # ghost window fix (no class, no title, no focus.)
      "match:class ^$ match:title ^$ match:xwayland 1 match:floating 1 match:fullscreen 0 match:pinned 0, no_focus on"

      # --- any float classes ---
      "match:class (floatingSmall), float on, size ${winSize.small}"
      "match:class (floatingMedium), float on, size ${winSize.medium}"

      # --- utility tools ---
      "match:class (clipse), float on, size ${winSize.small}"
      "match:class (bluetui), float on, size ${winSize.small}"
      "match:class (gazelle), float on, size ${winSize.medium}"
      "match:class (bandwhich), float on, size ${winSize.large}"
      "match:class (btop), float on, size ${winSize.large}"
      "match:class (bashmount), float on, size ${winSize.medium}"
      "match:class (xplr-picker), float on, center on, size ${winSize.medium}"

      # --- tui games ---
      "match:class (tetris), float on, size ${winSize.extraSmall}"

      # --- gui games ---
      "match:title .*[Mm]inecraft.*, opaque on, immediate on" # v26.1 fullscreen has 'm', window has 'M'
      "match:class ^(steam_app).*, opaque on, immediate on"

      # --- apps ---
      "match:class ^(firefox)$, opaque on"
      "match:class ^(org.qutebrowser.qutebrowser)$, opaque on"
      "match:class ^(vivaldi-stable)$, opaque on"
      "match:class ^(qimgv)$, float on, opaque on"
      "match:class ^(vlc)$, opaque on"
      "match:title ^(Proton Pass)$, opaque on, float on, size ${winSize.medium}"

      "match:class ^(steam)$, opaque on"
      "match:class ^(steam)$, match:title ^(Steam Settings)$, float on"
      "match:class ^(steam)$, match:title ^(Friends List)$, float on"
      "match:class ^(steam)$, match:title ^(Recordings & Screenshots)$, float on"

      "match:class ^(spotify)$, opaque on, workspace special:spotify silent"

      # account for waybar height and screen clipping on right and bottom sides
      "match:class ^(notify-history)$, float on, size (monitor_w*0.30) (monitor_h-27), move ((monitor_w*0.70)-3) (25)"
    ];
  };
}
