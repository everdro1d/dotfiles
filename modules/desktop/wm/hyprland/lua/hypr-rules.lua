local vars = require("vars")
local host_name = vars.host_name

local winSize = {
    -- Calculate floating window size based on terminal cell sizing
    -- in reference to another window.
    -- 1. Pick a window size and launch
    -- 2. Note window size and current cell size
    -- 3. Resize window and note down new cell size
    -- 4. Scale each input x, y based on original and target values
    --
    -- X = x * (A1 / B1) | 50 * (622 / 66) ~= 472
    -- Y = y * (A2 / B2) | 25 * (652 / 30) ~= 542
    --
    -- Where:
    --   A1, A2 = reference window size
    --   B1, B2 = reference cell size
    --   x, y   = new cell size
    --   X, Y   = new window size
    extraSmall = "472 542";
    small = "622 652";
    medium = "922 652";
    large = "1125 685";
    downscaleFullscreen = "1280 800";
    fullscreen = "1920 1200";
    upscaleFullscreen = "3840 2400";
}

-- Workspace Rules --------
-- hl.workspace_rule({ workspace = "1", on_created_empty = "kitty"       })
-- hl.workspace_rule({ workspace = "2", on_created_empty = "qutebrowser" })
-- ------------------------

-- Layer Rules ------------
hl.layer_rule({ match = { namespace = "waybar"          }, blur = true, ignore_alpha = 0 })
hl.layer_rule({ match = { namespace = "wlogout"         }, blur = true                   })
hl.layer_rule({ match = { namespace = "wlogout-wrapper" }, blur = true                   })
hl.layer_rule({ match = { namespace = "logout_dialog"   }, blur = true                   })
-- ------------------------

-- Window Rules -----------
-- Fixes
hl.window_rule({
  name = "disallow_maximize",
  match = {
    class = ".*",
  },
  suppress_event = "maximize",
})

hl.window_rule({
  name = "ghost_window_fix",
  match = {
    class = "^$",
    title = "^$",
    xwayland = true,
    float = true,
    fullscreen = true,
    pin = true,
  },
  no_focus = true,
})

-- Any float classes
hl.window_rule({
  name = "floating_class_small",
  match = {
    class = "(floatingSmall)",
  },
  float = true,
  size = winSize.small,
})

hl.window_rule({
  name = "floating_class_medium",
  match = {
    class = "(floatingMedium)",
  },
  float = true,
  size = winSize.medium,
})

hl.window_rule({
  name = "floating_class_large",
  match = {
    class = "(floatingLarge)",
  },
  float = true,
  size = winSize.large,
})

-- Util tools
hl.window_rule({
  name = "clipboard_history",
  match = {
    class = "(clipse)",
  },
  float = true,
  size = winSize.small,
})

hl.window_rule({
  name = "bluetooth_tui",
  match = {
    class = "(bluetui)",
  },
  float = true,
  size = winSize.small,
})

hl.window_rule({
  name = "wifi_tui",
  match = {
    class = "(gazelle)",
  },
  float = true,
  size = winSize.medium,
})

hl.window_rule({
  name = "bandwhich_monitor",
  match = {
    class = "(bandwhich)",
  },
  float = true,
  size = winSize.large,
})

hl.window_rule({
  name = "btop_floating",
  match = {
    class = "(btop)",
  },
  float = true,
  size = winSize.large,
})

hl.window_rule({
  name = "usb_mount_tui",
  match = {
    class = "(bashmount)",
  },
  float = true,
  size = winSize.medium,
})

hl.window_rule({
  name = "float_file_picker",
  match = {
    class = "(xplr-picker)",
  },
  float = true,
  center = true,
  size = winSize.medium,
})

-- TUI Games
hl.window_rule({
  name = "tetris_float",
  match = {
    class = "(tetris)",
  },
  float = true,
  size = winSize.extraSmall,
})

-- GUI Games
-- v26.1 fullscreen has 'm', window has 'M'
hl.window_rule({
  name = "games",
  match = {
    title = ".*[Mm]inecraft.*",
  },
  opaque = true,
  immediate = true,
})

hl.window_rule({
  name = "steam_games",
  match = {
    class = "^(steam_app).*",
  },
  opaque = true,
  immediate = true,
})

-- Apps
hl.window_rule({
  name = "firefox",
  match = {
    class = "^(firefox)$",
  },
  opaque = true,
})

hl.window_rule({
  name = "qutebrowser",
  match = {
    class = "^(org.qutebrowser.qutebrowser)$",
  },
  opaque = true,
})

hl.window_rule({
  name = "img_viewer",
  match = {
    class = "^(qimgv)$",
  },
  float = true,
  opaque = true,
})

hl.window_rule({
  name = "vlc_player",
  match = {
    class = "^(vlc)$",
  },
  opaque = true,
})

hl.window_rule({
  name = "proton_pass_float",
  match = {
    title = "^(Proton Pass)$",
  },
  opaque = true,
  float = true,
  size = winSize.medium,
})

hl.window_rule({
  name = "steam",
  match = {
    class = "^(steam)$",
  },
  opaque = true,
})

hl.window_rule({
  name = "steam_sub_windows",
  match = {
    class = "^(steam)$",
    title = "^(Recordings & Screenshots|Friends List|Steam Settings)$",
  },
  float = true,
})

local spotify_ws
if host_name == "nixdesk" then
    spotify_ws = 3
else
    spotify_ws = "special:spotify silent"
end

hl.window_rule({
  name = "spotify_special_ws",
  match = {
    class = "^(spotify)$",
  },
  opaque = true,
  workspace = spotify_ws,
})

-- account for waybar height and screen clipping on right and bottom sides
hl.window_rule({
  name = "notification_history_tui",
  match = {
    class = "^(notify-history)$",
  },
  float = true,
  size = "(monitor_w*0.30) (monitor_h-27)",
  move = "((monitor_w*0.70)-3) (25)",
})
-- ------------------------

hl.window_rule({
  name = "inkycap",
  match = {
    class = "^(inkycap)$",
  },
  opaque = true,
})
