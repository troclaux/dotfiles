#!/bin/bash
#
# Usage: finder.sh [extension]
# Picks a file, newest first, and opens it with its default app. With an
# extension (finder.sh pdf), lists only those files.

if [ -n "${1:-}" ]; then
	filter=(--extension "$1")
else
	filter=(--exclude '*.md' --exclude '*.txt')
fi

# --unrestricted: include hidden and gitignored files, like find did;
# stat + sort: newest first; sed: show ~ instead of the home folder
selected_file=$(fd --unrestricted --follow --type f --max-depth 3 --exclude '.git*' "${filter[@]}" -0 \
	. ~/Videos ~/Downloads ~/books ~/Documents ~/Games 2>/dev/null |
	xargs -0 -r stat -L -c '%Y %n' | sort -rn | cut -d' ' -f2- | sed "s|^$HOME/|~/|" |
	fuzzel --dmenu -p "Select file to open: ")

if [ -n "$selected_file" ]; then
	xdg-open "${selected_file/#\~/$HOME}"
fi
