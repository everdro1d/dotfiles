local vars = require("vars")
local pointerCursor = vars.pointerCursor
local useStandardNames = vars.useStandardNames

local mod = "SUPER"

-- Core Binds ---------------------
hl.bind(mod .. " + Q", hl.dsp.exec_cmd("kitty"), { submap_universal = true }) -- enable in all submaps in case stuck
hl.bind(mod .. " + C", hl.dsp.window.close())
hl.bind(mod .. " + M", hl.dsp.exit())

hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + O", hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }))
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))
-- --------------------------------

-- General Utils ------------------
hl.bind(mod .. " + SHIFT + P", hl.dsp.exec_cmd("hyprpicker -a"))
-- --------------------------------

-- Screenshot Utils ---------------
local path = (useStandardNames == true) and "Pictures" or "media/images"
-- Region
local region = string.format("if area=$(XCURSOR_THEME=%s XCURSOR_SIZE=%s slurp -d -b 00000066); then grim -g \"$area\" - | tee >(wl-copy) > ~/%s/screenshots/sc-region-$(date +%%F_%%T).png && notify-send 'Screenshot Taken - Region' 'Saved to clipboard and screenshots directory.'; fi", pointerCursor.name or "", pointerCursor.size or "20", path)
hl.bind("PRINT", hl.dsp.exec_cmd(region))
-- Focused Window
local focused_win = string.format("grim -g \"$(hyprctl activewindow -j | jq -r '\"\\(.at[0]),\\(.at[1]) \\(.size[0])x\\(.size[1])\"')\" - | wl-copy && wl-paste > ~/%s/screenshots/sc-window-$(date +%%F_%%T).png && notify-send 'Screenshot Taken - Focused Window' 'Saved to clipboard and screenshots directory.'", path)
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd(focused_win))
-- Focused Display
local focused_display = string.format("grim -o \"$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')\" - | wl-copy && wl-paste > ~/%s/screenshots/sc-display-$(date +%%F_%%T).png && notify-send 'Screenshot Taken - Focused Display' 'Saved to clipboard and screenshots directory.'", path)
hl.bind(mod .. " + PRINT", hl.dsp.exec_cmd(focused_display))
-- All Displays
local all_displays = string.format("grim - | wl-copy && wl-paste > ~/%s/screenshots/sc-all-$(date +%%F_%%T).png && notify-send 'Screenshot Taken - All Displays' 'Saved to clipboard and screenshots directory.'", path)
hl.bind(mod .. " + SHIFT + PRINT", hl.dsp.exec_cmd(all_displays))
-- --------------------------------

-- Apps & WP mgmt moved to hyprland.nix as extraConfig

-- Window Mgmt --------------------
hl.bind(mod .. " + LEFT",  hl.dsp.focus({ direction = "left"  }))
hl.bind(mod .. " + RIGHT", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + UP",    hl.dsp.focus({ direction = "up"    }))
hl.bind(mod .. " + DOWN",  hl.dsp.focus({ direction = "down"  }))
hl.bind(mod .. " + SHIFT + LEFT",  hl.dsp.window.swap({ direction = "left"  }))
hl.bind(mod .. " + SHIFT + RIGHT", hl.dsp.window.swap({ direction = "right" }))
hl.bind(mod .. " + SHIFT + UP",    hl.dsp.window.swap({ direction = "up"    }))
hl.bind(mod .. " + SHIFT + DOWN",  hl.dsp.window.swap({ direction = "down"  }))
-- --------------------------------

-- Workspaces ---------------------
hl.bind("ALT + TAB",          hl.dsp.focus({ workspace = "e+1" }))
hl.bind("ALT + SHIFT + TAB",  hl.dsp.focus({ workspace = "e-1" }))

for i = 1, 9 do
    hl.bind(mod .. " + " .. i,       hl.dsp.focus({ workspace = i        }))
    hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i  }))
end

hl.bind(mod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
-- --------------------------------

-- FN Keys ------------------------
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true, locked = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { repeating = true, locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { repeating = true, locked = true })

hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"), { locked = true })

hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { repeating = true, locked = true })
-- --------------------------------

-- Mouse Keys ---------------------
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.drag(), { mouse = true })
-- --------------------------------
