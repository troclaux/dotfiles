#!/bin/bash
#
# Steam's controller UI in fullscreen gamescope, at the focused monitor's
# resolution and refresh rate (gamescope defaults to 1280x720).

read -r width height refresh < <(swaymsg -t get_outputs -r |
	jq -r '.[] | select(.focused) | .current_mode | "\(.width) \(.height) \(.refresh / 1000 | round)"')

# -w/-h: resolution games see, -W/-H: output size, -r: refresh rate
exec gamescope -f -e -w "$width" -h "$height" -W "$width" -H "$height" -r "$refresh" -- steam -gamepadui
