#!/bin/bash
#
# Sets every connected monitor to its highest resolution, and the highest
# refresh rate at that resolution, and turns on adaptive sync (FreeSync).
# Sway on its own uses the monitor's "preferred" mode, which is often 60Hz.
#
# Runs once, then keeps running to handle monitors plugged in later. Started
# from the sway config with exec_always: on a reload it applies the modes
# again, and exits if another copy is already watching.

set -uo pipefail

# Outputs whose current mode isn't their best one, as "<name> <WxH@RHz>"
outputs_to_fix() {
	swaymsg -t get_outputs -r | jq -r '
		.[] | select(.active)
		| (.modes | max_by([.width * .height, .refresh])) as $best
		| select(.current_mode.width != $best.width or .current_mode.height != $best.height
			or .current_mode.refresh != $best.refresh)
		| "\(.name) \($best.width)x\($best.height)@\($best.refresh / 1000)Hz"'
}

declare -A tried_adaptive_sync

apply() {
	local name mode
	while read -r name mode; do
		swaymsg output "$name" mode "$mode" >/dev/null
	done < <(outputs_to_fix)

	# Once per monitor: monitors without adaptive sync reject it, and retrying
	# on every output event would loop
	for name in $(swaymsg -t get_outputs -r | jq -r '.[] | select(.active) | .name'); do
		if [ -z "${tried_adaptive_sync[$name]:-}" ]; then
			tried_adaptive_sync[$name]=1
			swaymsg output "$name" adaptive_sync on >/dev/null 2>&1
		fi
	done
}

apply

exec 9>"${XDG_RUNTIME_DIR:-/tmp}/sway_best_modes.lock"
flock -n 9 || exit 0

# Output events fire when a monitor is plugged in, unplugged or reconfigured
swaymsg -t subscribe -m '["output"]' | while read -r _; do
	apply
done
