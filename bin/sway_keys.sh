#!/bin/bash
#
# Lists the sway keybindings in fuzzel, as "keys  command", and runs the one you
# pick. Reads the config itself, so the list always matches it. Bindings inside
# modes (resize, ...) are left out, they only work in their mode.

config="$HOME/.config/sway/config"

# "<keys>\t<command>" per binding, with the config's variables ($mod, $term, ...)
# filled in. config.local is read too, since it can change the variables
bindings=$(awk '
	{ sub(/^[ \t]+/, "") }
	/^mode / { in_mode = 1 }
	in_mode { if ($0 == "}") in_mode = 0; next }
	$1 == "set" {
		name = $2
		sub(/^set[ \t]+[^ \t]+[ \t]+/, "")
		vars[name] = $0
		next
	}
	$1 == "bindsym" {
		sub(/^bindsym[ \t]+/, "")
		while ($0 ~ /^--/) sub(/^--[^ \t]+[ \t]+/, "")
		keys = $1
		sub(/^[^ \t]+[ \t]+/, "")
		n++; bind_keys[n] = keys; bind_cmd[n] = $0
	}
	END {
		# Longest names first, so $altgr is not read as $alt followed by "gr"
		for (name in vars) names[++count] = name
		for (i = 1; i <= count; i++)
			for (j = i + 1; j <= count; j++)
				if (length(names[j]) > length(names[i])) { t = names[i]; names[i] = names[j]; names[j] = t }
		for (b = 1; b <= n; b++) {
			for (i = 1; i <= count; i++) {
				gsub("\\" names[i], vars[names[i]], bind_keys[b])
				gsub("\\" names[i], vars[names[i]], bind_cmd[b])
			}
			k = bind_keys[b]
			gsub("Mod4", "Super", k); gsub("Mod1", "Alt", k); gsub("Mod5", "AltGr", k)
			print k "\t" bind_cmd[b]
		}
	}' "$config" "$config.local" 2>/dev/null)

# --index: fuzzel prints the picked line's number, so the command needn't be parsed back
index=$(awk -F'\t' '{ printf "%-28s %s\n", $1, $2 }' <<<"$bindings" |
	fuzzel --dmenu --index --width 100 -p "Keybinding: ")

if [ -n "$index" ]; then
	swaymsg "$(sed -n "$((index + 1))p" <<<"$bindings" | cut -f2-)"
fi
