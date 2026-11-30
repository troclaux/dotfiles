#!/bin/bash

# sway starts it without .zshrc's DOTFILES: use the repo this script is in
DOTFILES="${DOTFILES:-$(dirname "$(dirname "$(readlink -f "$0")")")}"

PROMPTS_PATH="$DOTFILES/prompts"
# %P: paths relative to prompts/
selected_file=$(find "$PROMPTS_PATH" -type f -printf '%P\n' | fuzzel --dmenu -p 'Select prompt to paste: ')
# cancelled: don't type anything
[ -n "$selected_file" ] || exit 0
selected_prompt_content=$(cat "$PROMPTS_PATH/$selected_file")
wtype "$(echo -e "$selected_prompt_content\n\n")"
