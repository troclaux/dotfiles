#!/bin/bash
#
# Usage: change_display_configuration.sh <display1> <display1 position> <display2> <display2 position>
# The sway config passes its $display1, $display2 and position variables.

display1="$1" display1_position="$2" display2="$3" display2_position="$4"

choices="0) [❌][❌]
1) [✅][❌]
2) [✅][✅]
3) [❌][✅]"

choice=$(echo -e "$choices" | fuzzel --dmenu -p "Select display configuration: ")

case "$choice" in
"0) [❌][❌]")
	wlr-randr --output "$display1" --off --output "$display2" --off
	;;
"1) [✅][❌]")
	wlr-randr --output "$display1" --on --output "$display2" --off
	;;
"2) [✅][✅]")
	wlr-randr --output "$display1" --pos "$display1_position" --on --output "$display2" --pos "$display2_position" --on
	;;
"3) [❌][✅]")
	wlr-randr --output "$display1" --off --output "$display2" --on
	;;
*)
	echo "Invalid choice or cancelled."
	;;
esac
