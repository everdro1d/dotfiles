local vars = require("00-vars")
local mod = vars.mod or "SUPER"
local light_arg = vars.light_arg

-- Core Binds ---------------------
hl.bind(mod .. " + Q", hl.dsp.exec_cmd("kitty"), { submap_universal = true }) -- enable in all submaps in case stuck
hl.bind(mod .. " + C", hl.dsp.window.close())
hl.bind(mod .. " + M", hl.dsp.exit())

hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
-- --------------------------------

-- General Utils ------------------
hl.bind(mod .. " + SHIFT + P", hl.dsp.exec_cmd("hyprpicker -a"))
-- --------------------------------

-- Screenshot Utils ---------------
-- Region
hl.bind("PRINT",                    hl.dsp.exec_cmd("if area=$(XCURSOR_THEME=Vimix-cursors XCURSOR_SIZE=24 slurp -d -b 00000066); then grim -g \"$area\" - | tee >(wl-copy) > ~/media/images/screenshots/sc-region-$(date +%F_%T).png && notify-send 'Screenshot Taken - Region' 'Saved to clipboard and screenshots directory.'; fi"))
-- Focused Window
hl.bind("SHIFT + PRINT",            hl.dsp.exec_cmd("grim -g \"$(hyprctl activewindow -j | jq -r '\"\\(.at[0]),\\(.at[1]) \\(.size[0])x\\(.size[1])\"')\" - | wl-copy && wl-paste > ~/media/images/screenshots/sc-window-$(date +%F_%T).png && notify-send 'Screenshot Taken - Focused Window' 'Saved to clipboard and screenshots directory.'"))
-- Focused Display
hl.bind(mod .. " + PRINT",          hl.dsp.exec_cmd("grim -o \"$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')\" - | wl-copy && wl-paste > ~/media/images/screenshots/sc-display-$(date +%F_%T).png && notify-send 'Screenshot Taken - Focused Display' 'Saved to clipboard and screenshots directory.'"))
-- All Displays
hl.bind(mod .. " + SHIFT + PRINT",  hl.dsp.exec_cmd("grim - | wl-copy && wl-paste > ~/media/images/screenshots/sc-all-$(date +%F_%T).png && notify-send 'Screenshot Taken - All Displays' 'Saved to clipboard and screenshots directory.'"))
-- --------------------------------

-- Apps ---------------------------
hl.bind(mod .. " + R", hl.dsp.exec_cmd("anyrun"))
hl.bind(mod .. " + W", hl.dsp.exec_cmd("pgrep 'waybar' && pkill 'waybar' || waybar"))
hl.bind(mod .. " + P", hl.dsp.exec_cmd("wlogout-wrapper"))
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + B", hl.dsp.exec_cmd("qutebrowser"))
-- clip history tui
hl.bind(mod .. " + SHIFT + V", hl.dsp.exec_cmd("kitty --class clipse -e 'clipse'"))
-- notification history tui
hl.bind(mod .. " + SHIFT + N", hl.dsp.exec_cmd("pgrep '^(notify-history)$' && pkill '^(notify-history)$' || kitty --class 'notify-history' -e notify-history"))
-- --------------------------------

-- Wallpaper Mgmt -----------------
hl.bind(mod .. " + PERIOD",         hl.dsp.exec_cmd("hyprpaper-randomizer " .. light_arg))
hl.bind(mod .. " + SHIFT + PERIOD", hl.dsp.exec_cmd("hyprpaper-randomizer --back"))
-- --------------------------------

-- Window Mgmt --------------------
hl.bind(mod .. " + LEFT",  hl.dsp.focus({ direction = "l" }))
hl.bind(mod .. " + RIGHT", hl.dsp.focus({ direction = "r" }))
hl.bind(mod .. " + UP",    hl.dsp.focus({ direction = "u" }))
hl.bind(mod .. " + DOWN",  hl.dsp.focus({ direction = "d" }))
hl.bind(mod .. " + SHIFT + LEFT",  hl.dsp.window.swap({ direction = "left" }))
hl.bind(mod .. " + SHIFT + RIGHT", hl.dsp.window.swap({ direction = "right" }))
hl.bind(mod .. " + SHIFT + UP",    hl.dsp.window.swap({ direction = "up" }))
hl.bind(mod .. " + SHIFT + DOWN",  hl.dsp.window.swap({ direction = "down" }))

hl.bind(mod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    hl.bind("RIGHT",  hl.dsp.window.resize({ x = 10, y = 0, relative = true}), { repeating = true })
    hl.bind("LEFT",   hl.dsp.window.resize({ x = -10, y = 0, relative = true}), { repeating = true })
    hl.bind("UP",     hl.dsp.window.resize({ x = 0, y = 10, relative = true}), { repeating = true })
    hl.bind("DOWN",   hl.dsp.window.resize({ x = 0, y = -10, relative = true}), { repeating = true })

    hl.bind("ESCAPE", hl.dsp.submap("reset"))
end)
-- --------------------------------

-- Workspaces ---------------------
hl.bind("ALT + TAB",          hl.dsp.focus({ workspace = "e+1" }))
hl.bind("ALT + SHIFT + TAB",  hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mod .. " + code:10",          hl.dsp.focus({ workspace = "1" }))
hl.bind(mod .. " + SHIFT + code:10",  hl.dsp.window.move({ workspace = "1" }))
hl.bind(mod .. " + code:11",          hl.dsp.focus({ workspace = "2" }))
hl.bind(mod .. " + SHIFT + code:11",  hl.dsp.window.move({ workspace = "2" }))
hl.bind(mod .. " + code:12",          hl.dsp.focus({ workspace = "3" }))
hl.bind(mod .. " + SHIFT + code:12",  hl.dsp.window.move({ workspace = "3" }))
hl.bind(mod .. " + code:13",          hl.dsp.focus({ workspace = "4" }))
hl.bind(mod .. " + SHIFT + code:13",  hl.dsp.window.move({ workspace = "4" }))
hl.bind(mod .. " + code:14",          hl.dsp.focus({ workspace = "5" }))
hl.bind(mod .. " + SHIFT + code:14",  hl.dsp.window.move({ workspace = "5" }))
hl.bind(mod .. " + code:15",          hl.dsp.focus({ workspace = "6" }))
hl.bind(mod .. " + SHIFT + code:15",  hl.dsp.window.move({ workspace = "6" }))
hl.bind(mod .. " + code:16",          hl.dsp.focus({ workspace = "7" }))
hl.bind(mod .. " + SHIFT + code:16",  hl.dsp.window.move({ workspace = "7" }))
hl.bind(mod .. " + code:17",          hl.dsp.focus({ workspace = "8" }))
hl.bind(mod .. " + SHIFT + code:17",  hl.dsp.window.move({ workspace = "8" }))
hl.bind(mod .. " + code:18",          hl.dsp.focus({ workspace = "9" }))
hl.bind(mod .. " + SHIFT + code:18",  hl.dsp.window.move({ workspace = "9" }))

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
