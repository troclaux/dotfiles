#!/bin/bash
#
# Usage: change_display_configuration.sh <display1> <display1 position> <display2> [layout]
# The sway config passes its $display1, $display1_position and $display2 variables.
# Without a layout (0-3), asks for one with fuzzel.

display1="$1" display1_position="$2" display2="$3"

choices="1) $display1 only
2) $display1 and $display2 (on its right)
3) $display2 only
0) Both off"

if [ -n "${4:-}" ]; then
	choice=$(echo -e "$choices" | grep "^$4)")
else
	choice=$(echo -e "$choices" | fuzzel --dmenu -p "Select display configuration: ")
fi

# the number before ")"
case "${choice%%)*}" in
0)
	wlr-randr --output "$display1" --off --output "$display2" --off
	;;
1)
	wlr-randr --output "$display1" --on --output "$display2" --off
	;;
2)
	wlr-randr --output "$display1" --pos "$display1_position" --on --output "$display2" --on
	# Place display2 right of display1, using display1's width at its current mode and scale
	x=$(swaymsg -t get_outputs -r | jq -r --arg name "$display1" '.[] | select(.name == $name) | .rect.x + .rect.width')
	y=${display1_position#*,}
	wlr-randr --output "$display2" --pos "$x,$y"
	;;
3)
	wlr-randr --output "$display1" --off --output "$display2" --on
	;;
*)
	echo "Invalid choice or cancelled."
	;;
esac
