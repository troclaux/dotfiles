# Sway tutorial

Sway is installed by `./setup_workstation.sh --sway`. It's added as an extra session on the login screen, and the default session isn't changed.

## Logging in

1. On the login screen (GDM), click your name, then the gear icon in the bottom-right corner, and choose **Sway**.
2. To go back to GNOME, exit Sway with `Super+Shift+e` and choose GNOME the same way.

`swaymsg` only works inside a Sway session. Running it from GNOME fails with `Unable to retrieve socket path`.

## Keybindings

`Super` is the Windows key. `Alt` and `AltGr` are the keys themselves.

### Basics

| Keys | Action |
| --- | --- |
| `Super+Return` | Open or focus the kitty terminal |
| `Super+d` | App launcher (fuzzel) |
| `Super+F1` | Search the keybindings and run one |
| `Super+q` / `Alt+F4` | Close window |
| `Super+Shift+c` | Reload config |
| `Super+Shift+e` | Exit Sway (asks first) |

### Windows

| Keys | Action |
| --- | --- |
| `Super+h/j/k/l` or arrows | Move focus |
| `Super+Shift+h/j/k/l` or arrows | Move window |
| `Super+f` | Fullscreen |
| `Super+Shift+space` | Toggle floating |
| `Super+space` | Switch focus between floating and tiled windows |
| Hold `Super` + drag | Move a floating window (right-drag resizes it) |
| `Super+r`, then `h/j/k/l`, then `Esc` | Resize mode |
| `Super` + scroll / `Super+Shift` + scroll | Resize the window under the mouse: height / width |
| `Super+Tab` | Window picker |

### Layout

New windows open as tabs.

| Keys | Action |
| --- | --- |
| `Super+w` | Tabbed |
| `Super+s` | Stacking |
| `Super+e` | Side-by-side split, toggling horizontal and vertical |
| `Super+b` / `Super+v` | Next window opens beside / below |
| `Super+a` | Focus parent container |

### Workspaces

| Keys | Action |
| --- | --- |
| `Super+1…0` | Go to workspace 1–10 |
| `Super+Shift+1…0` | Move window to workspace |
| `Super+Ctrl+h/l` or `←/→` | Previous / next workspace |
| `Alt+Tab` | Back to the previous workspace |
| `Super+Escape` / `Alt+Escape` | Hide window to the scratchpad / show it |

Apps open on fixed workspaces: kitty on 1, browsers on 2, Steam on 3, Telegram, Grok Bot and OpenBot on 4, Okular on 5, Firefox on 7.

### Monitors

| Keys | Action |
| --- | --- |
| `Super+Alt+h/l` or `←/→` | Focus the monitor to the left / right |
| `Super+Alt+Shift+h/l` or `←/→` | Move the window to that monitor (focus follows) |
| `Super+Ctrl+Shift+arrows` | Move the whole workspace to another monitor |

Every monitor, including one plugged in later, is set to its highest resolution and the highest refresh rate at that resolution, with FreeSync on when the monitor supports it (`bin/sway_best_modes.sh`). Workspace 2 goes to a second monitor when one is connected. A new monitor is placed to the right automatically.

### Apps

Each key opens the app, or focuses it if it's already running.

| Keys | App |
| --- | --- |
| `Alt+j` | Brave |
| `Alt+i` | Firefox |
| `Alt+n` | Nautilus |
| `Alt+z` | Telegram |
| `Alt+k` | Evince |
| `Alt+o` | Okular |
| `Alt+r` | Rhythmbox |
| `Alt+g` | Grok Bot |
| `Alt+b` | OpenBot |
| `Super+g` | Focus the running Steam game; with none running, Steam couch mode in gamescope, at the focused monitor's resolution and refresh rate (quit Steam first) |

### Media, notifications and clipboard

| Keys | Action |
| --- | --- |
| Volume keys, or `Super+x` / `Super+z` / `Super+m` | Volume up / down / mute (with an on-screen popup) |
| Controller guide button (Steam/PS/Xbox) + D-pad up / down | Volume up / down |
| Mic mute key | Mute microphone |
| `AltGr+x` / `AltGr+z` | Microphone volume up / down |
| Media keys, or `AltGr+j` / `AltGr+k` / `AltGr+l` | Previous / play-pause / next |
| `Super+Shift+n` / `Super+Ctrl+n` | Dismiss / reopen last notification |
| `Super+u` | Focus the window that sent the latest notification |
| Left click on a notification | Run its default action and focus the window that sent it (only notifications with a default action; for notify-send, pass `-A default=Open`) |
| `Alt+v` | Clipboard history |
| `AltGr+p` | Pick a prompt from `prompts/` and type it |

### Screenshots

| Keys | Action |
| --- | --- |
| `Print` | Area, copied to the clipboard |
| `Ctrl+Print` | Flameshot: select an area and draw on it, then copy or save |
| `Shift+Print` | Whole screen, saved to the Pictures folder and copied |
| `Super+Print` | Area, saved and copied |
| `Alt+Print` | Area, saved and opened |
| `AltGr+Print` | Focused window, saved and copied |

### Lock and power

| Keys | Action |
| --- | --- |
| `Ctrl+Alt+l` | Lock |
| `Ctrl+Alt+s` / power key | Lock and suspend |
| Closing the lid | Suspend (it locks first) |
| 5 minutes idle | Lock (screens turn off after 10) |

## Terminal commands

| Command | What it does |
| --- | --- |
| `swaymsg -t get_outputs` | List monitors, their modes and adaptive sync |
| `swaymsg -t get_tree \| fzf` | Find a window's `app_id` or `class`, for window rules |
| `swaymsg reload` | Reload the config (same as `Super+Shift+c`) |
| `sway -C` | Check the config for errors without applying it |

## How the config is organized

The config is `sway/.config/sway/config`.

- **Variables**: `set $mod Mod4` makes `$mod` mean Super. `$primary` and `$secondary` list the monitors workspaces go to.
- **Input and output**: `input` sets the keyboard layout (Brazilian, Caps Lock acts as Escape). `output` sets wallpaper, resolution, refresh rate and adaptive sync per monitor.
- **Keybindings**: `bindsym <keys> <command>`. `exec` launches a program, and `--locked` makes the binding work on the lock screen too.
- **Window rules**: `for_window [criteria] command` runs when a matching window opens, `assign` pins an app to a workspace and `no_focus` stops a window from taking focus. Match Wayland apps with `app_id=` and X11 apps (Steam, games, Brave) with `class=`.
- **Modes**: a separate set of keybindings, like resize mode (`Super+r`).
- **Autostart**: `exec` runs once when Sway starts, `exec_always` runs again on every reload.
- **Idle**: `swayidle` locks the screen after 5 minutes idle, turns the monitors off after 10, and locks before suspend. Fullscreen windows (games, videos) keep it awake.
- **Per-machine settings**: `~/.config/sway/config.local` (gitignored) is read right after the variables, so it can set this machine's `$display1`, `$display1_position` and `$display2` (placed right of `$display1`), plus `output` lines and the `workspace N output ...` lines that put workspaces on monitors.
