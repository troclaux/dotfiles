#!/bin/bash

# sway starts it without .zshrc's DOTFILES: use the repo this script is in
DOTFILES="${DOTFILES:-$(dirname "$(dirname "$(readlink -f "$0")")")}"

PROMPTS_PATH="$DOTFILES/prompts"
selected_file=$(find "$PROMPTS_PATH" -type f | fuzzel --dmenu -p 'Select prompt to paste: ')
selected_prompt_content=$(cat "$selected_file")
wtype "$(echo -e "$selected_prompt_content\n\n")"
