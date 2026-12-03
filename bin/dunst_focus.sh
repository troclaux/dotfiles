#!/bin/bash
#
# Clicking a notification focuses the window of the app that sent it.
# The click makes dunst send the app an ActionInvoked D-Bus signal (see
# mouse_left_click in dunstrc). The app reacts to it (opens the chat, switches
# to the kitty tab, ...), but sway doesn't let it take the focus, so this
# watches for the signal and focuses the app's window.
# Clicking only works for notifications with a default action, which apps like
# Firefox, Brave, Telegram and kitty add. For notify-send, pass -A default=Open: it
# also keeps notify-send running, so its window can be found (Super+u needs that too).
#
# Usage: dunst_focus.sh         watch for clicks (sway starts it)
#        dunst_focus.sh --last  focus the window that sent the latest notification

LAST=${XDG_RUNTIME_DIR:-/tmp}/dunst_focus_last # pid of that window

if [ "${1:-}" = --last ]; then
	[ -s "$LAST" ] && swaymsg "[pid=$(cat "$LAST")] focus" >/dev/null
	exit
fi

# Prints the pid of the sway window that process $1 belongs to
window_pid() {
	local pid=$1 window_pids cgroup window session
	window_pids=$(swaymsg -t get_tree -r | jq '.. | objects | .pid? // empty')

	# Flatpak apps send it through a D-Bus proxy, a separate process in the app's cgroup
	cgroup=$(cat "/proc/$pid/cgroup" 2>/dev/null)
	if [[ $cgroup == *app-flatpak-* ]]; then
		for window in $window_pids; do
			if [ "$(cat "/proc/$window/cgroup" 2>/dev/null)" = "$cgroup" ]; then
				echo "$window"
				return
			fi
		done
	fi

	# Others send it from the window's process or a child of it (notify-send in a terminal)
	while [ "${pid:-0}" -gt 1 ]; do
		if grep -qx "$pid" <<<"$window_pids"; then
			echo "$pid"
			return
		fi
		# A tmux pane isn't a child of the terminal: go on from the terminal of
		# a client attached to the pane's session
		session=$(tmux list-panes -a -F '#{pane_pid} #{session_id}' 2>/dev/null |
			awk -v pid="$pid" '$1 == pid { print $2; exit }')
		if [ -n "$session" ]; then
			pid=$(tmux list-clients -t "$session" -F '#{client_pid}' | head -n1)
		else
			pid=$(ps -o ppid= -p "$pid" | tr -d ' ')
		fi
	done
}

declare -A windows # D-Bus name of an app that sent a notification -> pid of its window

busctl --user monitor --json=short \
	--match "type='method_call',interface='org.freedesktop.Notifications',member='Notify'" \
	--match "type='signal',interface='org.freedesktop.Notifications',member='ActionInvoked'" |
	while read -r msg; do
		read -r member sender destination < <(jq -r '"\(.member) \(.sender) \(.destination)"' <<<"$msg")

		# Find the window now: the sender may quit right after the click (notify-send does)
		if [ "$member" = Notify ]; then
			pid=$(busctl --user call org.freedesktop.DBus /org/freedesktop/DBus \
				org.freedesktop.DBus GetConnectionUnixProcessID s "$sender" | cut -d' ' -f2)
			windows[$sender]=$(window_pid "$pid")
			if [ -n "${windows[$sender]}" ]; then
				echo "${windows[$sender]}" >"$LAST"
			fi
		# ActionInvoked only goes to the app that sent the notification
		elif [ -n "${windows[$destination]}" ]; then
			swaymsg "[pid=${windows[$destination]}] focus" >/dev/null
		fi
	done
