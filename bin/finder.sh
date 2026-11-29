#!/bin/bash

# --unrestricted: include hidden and gitignored files, like find did
find_files=$(fd --unrestricted --follow --type f --max-depth 3 --exclude '.git*' --exclude '*.md' --exclude '*.txt' \
	. ~/Videos ~/Downloads ~/books ~/Documents 2>/dev/null)

selected_file=$(echo "$find_files" | fuzzel --dmenu --width 120 -p "Select file to open: ")

if [ -n "$selected_file" ]; then
	xdg-open "$selected_file"
fi
