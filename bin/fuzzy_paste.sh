#!/bin/bash

# scripts/buffer.txt in the repo this script is in (not tracked)
file="$(dirname "$(dirname "$(readlink -f "$0")")")/scripts/buffer.txt"

# sway runs this without a terminal: open the new file in kitty to add the first lines
if [ ! -f "$file" ]; then
	touch "$file"
	kitty nvim "$file" &
	exit 0
fi

selected_line=$(cat "$file" | fuzzel --dmenu -p "Select text to copy: ")

if [ -n "$selected_line" ]; then
	echo -n "$selected_line" | wl-copy
fi
