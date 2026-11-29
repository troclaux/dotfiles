# tmux tutorial

The config is `tmux/.tmux.conf`, linked to `~/.tmux.conf`. Opening a terminal starts tmux, or attaches to the running server (`.zshrc` does this, except over SSH).

tmux has **sessions** (one per project), each with **windows** (like tabs), each split into **panes**. Closing the last window of a session switches to another session instead of leaving tmux.

## Keybindings

The prefix is `Ctrl+Space`: press it, let go, then press the key. `Ctrl+Space ?` lists every keybinding.

Windows and panes are numbered from 1, and windows are renumbered when one closes.

### Sessions

| Keys | Action |
| --- | --- |
| `Ctrl+Space f` | Pick a folder with fzf and open or switch to its session (tmux-sessionizer) |
| `Ctrl+Space b` | Previous session |
| `Ctrl+Space s` | List sessions |
| `Ctrl+Space $` | Rename the session |
| `Ctrl+Space d` | Detach (tmux keeps running) |

`Ctrl+f` in zsh and in Neovim also runs tmux-sessionizer. It lists zoxide's most used folders first, then the folders in `~`, `~/Documents` and `~/draft`. If the folder has a `.tmux-sessionizer` file (or there's one in `~`), it's sourced in the new session.

These open a session for a fixed folder:

| Keys | Folder |
| --- | --- |
| `Ctrl+Space h` | `~` |
| `Ctrl+Space g` | `~/dotfiles` |
| `Ctrl+Space j` | `~/draft` |
| `Ctrl+Space u` | `~/Documents/notes` |
| `Ctrl+Space k` | `~/Documents/personal` |
| `Ctrl+Space l` | `~/Documents/notes` |
| `Ctrl+Space m` | `~/Music` |

### Windows

| Keys | Action |
| --- | --- |
| `Ctrl+Space c` | New window |
| `Ctrl+Space y` | New window in first place |
| `Ctrl+Space 1…9` | Go to window 1–9 |
| `Ctrl+Space n` / `p` | Next / previous window |
| `Ctrl+Space ^` | Last window |
| `Ctrl+Space w` | List windows of all sessions |
| `Ctrl+Space ←` / `→` | Move the window left / right |
| `Ctrl+Space ,` | Rename the window |
| `Ctrl+Space &` | Close the window |
| `Ctrl+Space v` | Go to the window named `nvim` |
| `Ctrl+Space t` | Open `~/arthur/TODO.md` in Neovim in a new window |
| `Ctrl+Space i` | Look up a command or language on cht.sh |

### Panes

| Keys | Action |
| --- | --- |
| `Ctrl+Space %` / `"` | Split side by side / top and bottom |
| `Ctrl+Space H/J/K/L` | Move to the pane left / down / up / right (repeat the letter without the prefix) |
| `Ctrl+Space z` | Zoom the pane (again to unzoom) |
| `Ctrl+Space x` | Close the pane |

The mouse works too: click to focus a pane or window, drag borders to resize, scroll to see history.

### Copy mode

`Ctrl+Space [` enters copy mode, to scroll back and copy. It uses vim keys, and keeps 50000 lines of history.

| Keys | Action |
| --- | --- |
| `v` / `V` | Start selecting / select the line |
| `y` | Copy the selection to the system clipboard and leave |
| `Y` | Copy to the end of the line and leave |
| `d` / `u` | Half page down / up |
| `H` / `L` | Start / end of the line |
| `[` / `]` | Previous / next shell prompt, to jump between command outputs |
| `/` / `?` | Search down / up |
| `q` | Leave |

`Ctrl+Space ]` pastes the system clipboard.

### Config

| Keys | Action |
| --- | --- |
| `Ctrl+Space r` | Reload the config |
| `Ctrl+Space Ctrl+Space` | Send `Ctrl+Space` to the program inside, like Neovim's completion menu |

## Terminal commands

| Command | What it does |
| --- | --- |
| `tmux ls` | List sessions |
| `tmux attach -t <name>` | Attach to a session |
| `tmux kill-session -t <name>` | Close a session |
| `tmux kill-server` | Close every session |
| `tmux-sessionizer [folder]` | Open or switch to a folder's session |
| `tmux-windowizer <name> <command>` | Run a command in a window of the current session, creating it if needed |

## How the config is organized

- **Prefix**: `Ctrl+Space`, in place of the default `Ctrl+b`.
- **Terminal**: true color, extended keys (so Neovim can tell `Tab` from `Ctrl+i`), focus events and image passthrough for Neovim in kitty.
- **Clipboard**: copy mode copies with `wl-copy`, so it works in Wayland sessions like sway and GNOME.
- **Status bar**: at the top.
- **Scripts**: the `bin/tmux-*` scripts are linked into `/usr/local/bin` by `setup_workstation.sh`.
