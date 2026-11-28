#!/bin/bash

# scripts/buffer.txt in the repo this script is in (not tracked)
file="$(dirname "$(dirname "$(readlink -f "$0")")")/scripts/buffer.txt"

if [ ! -f "$file" ]; then
	nvim "$file"
fi

selected_line=$(cat "$file" | fuzzel --dmenu -p "Select text to copy: ")

if [ -n "$selected_line" ]; then
	echo -n "$selected_line" | wl-copy
fi
