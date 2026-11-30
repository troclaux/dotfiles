#!/bin/bash
#
# Picks a window, shown as "app — title", and focuses it. Lists each window, so
# two windows of the same app can be told apart.

# "<con_id>\t<app> — <title>"; only windows have a pid
windows=$(swaymsg -t get_tree -r | jq -r '
	.. | objects | select(.pid?)
	| "\(.id)\t\(.app_id // .window_properties.class) — \(.name)"')

# --index: fuzzel prints the picked line's number, so titles needn't be unique
index=$(cut -f2- <<<"$windows" | fuzzel --dmenu --index -p "Focus window: ")

if [ -n "$index" ]; then
	id=$(sed -n "$((index + 1))p" <<<"$windows" | cut -f1)
	swaymsg "[con_id=$id] focus"
fi
