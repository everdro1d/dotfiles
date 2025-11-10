#!/usr/bin/env bash

# remember current workspace
current_ws=$(hyprctl activeworkspace | awk 'NR==1 {print $3}' | tr -d '\n')

# move to temporary workspace
hyprctl dispatch workspace 99 >> /dev/null

current_monitor_state=$(hyprctl monitors | awk '
                        /Monitor/ { name=$2 }
                        /^[[:space:]]*[0-9]+x[0-9]+@[0-9.]+/ {
                            split($1,res,"@"); split($2,pos,"x")
                            resolution=$1
                            refresh=$2
                            sub(/at/,"",$0)
                            split($0,a," ")
                            resolution_refresh=a[1]
                            position=a[2]
                        }
                        /^[[:space:]]*scale:/ { scale=$2 }
                        END {
                            print name "," resolution_refresh "," position "," scale
                        }')

hyprctl keyword monitor "$(echo "$current_monitor_state" | sed 's/,[^,]*$/,'0.5'/')" >> /dev/null

# launch tplay - generally looks good where -c = 0 (rounder) or -c = " ░▒▓█" (more full)
kitty --class tplay --override font_size=1 --override background_opacity=1 tplay "$1" -c $2 &

# get the PID of Kitty
kitty_pid=$!

# wait for it to exit
wait $kitty_pid

hyprctl keyword monitor "${current_monitor_state}" >> /dev/null

# return to previous workspace
hyprctl dispatch workspace "$current_ws" >> /dev/null

