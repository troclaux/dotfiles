# Neovim tutorial

The config is `nvim/.config/nvim`, linked to `~/.config/nvim`. `./scripts/reinstall_nvim.sh` installs Neovim and the plugins (see [`reinstall_nvim.md`](reinstall_nvim.md)). It needs Neovim 0.12 or later.

## Keybindings

`Leader` is `Space`. Press `Space` and wait to see the available keys (which-key), or use `Space f k` to search every keybinding.

### Basics

| Keys | Action |
| --- | --- |
| `Space i` | Save |
| `Space o` | Quit |
| `Tab` | Next window |
| `ç` | Close all other windows |
| `\` | Go to the leftmost window and close the others |
| `Ctrl+b` | Previous buffer |
| `yp` | Copy the file's full path to the clipboard |

The clipboard is shared with the system, so `y` and `p` copy and paste outside Neovim too.

### Moving and editing

| Keys | Action |
| --- | --- |
| `H` / `L` / `M` | Start / end / middle of the line (`H` and `L` also work in visual mode) |
| `J` | Join with the next line, keeping the cursor in place |
| `gp` | Select the text just pasted |
| `p` in visual mode | Paste over the selection and keep what you pasted |
| `Ctrl+d` / `Ctrl+u`, `n` / `N` | Scroll / jump to search result, keeping the cursor centered |
| `{` then `Enter` in insert mode | Close the curly brace |

### Search and replace

| Keys | Action |
| --- | --- |
| `Space rr` | Start `:%s/` (in visual mode, `:s/` on the selection) |
| `Space rn` | Change the word under the cursor, then `.` changes the next one |
| `Space rp` | Search and replace in the whole project (grug-far) |
| `Space rw` | Remove trailing whitespace |
| `Space rm` | Remove `^M` (Windows line endings) |
| `Space tc` | Title Case the current line |
| `Space n` / `Space m` in visual mode | Run a normal command / the macro in register `w` on each line |

### Finding files and text

| Keys | Action |
| --- | --- |
| `Ctrl+p` | Git files (all files outside a git repo) |
| `Ctrl+h` | All files |
| `Ctrl+j` | Search text in the project |
| `Ctrl+k` | Symbols in the current file |
| `Space fw` | Search the word under the cursor, or the selection |
| `Space fh` / `Space fk` | Search help / keybindings |
| `Space fc` | Clipboard history |
| `-` or `Space e` | File explorer (oil): edit the listing like a file and save to rename, create or delete (deleted files go to the trash) |
| `Space Space` | Outline of the current file (aerial) |
| `F5` | Undo tree |

### Harpoon

Pin the files you're working on and jump to them with one key.

| Keys | Action |
| --- | --- |
| `Space m` | Pin the current file |
| `Space n` | Show and edit the pinned files |
| `Space h/j/k/l/ç` | Go to pinned file 1–5 |
| `Space C` | Unpin all files |

### Code

| Keys | Action |
| --- | --- |
| `gd` | Go to definition |
| `K` | Show documentation |
| `grn` / `gra` / `grr` | Rename / code action / references (Neovim defaults) |
| `Space cf` | Format the file or selection |
| `Space tr` | Split or join a block (an argument list, table, ...) over lines |
| `gcc` / `gc` | Comment the line / selection |
| `]f` `[f` / `]c` `[c` | Next / previous function / class (capital letter for its end) |
| `Alt+L` / `Alt+H` | Swap the argument with the next / previous one |
| `Space M` | Mason, to install language servers, formatters and linters |

Only errors are shown inline. Formatters: stylua (Lua), shfmt (shell), ruff (Python). Linters run on open and save: eslint_d, pylint, tflint, markdownlint-cli2, each only if it's installed.

### Text objects

Use these after an operator, like `d`, `c`, `y` or `v`. `i` is inside, `a` includes the surroundings.

| Keys | Selects |
| --- | --- |
| `if` / `af` | Function |
| `ic` / `ac` | Class |
| `io` / `ao` | Block, `if` or loop |
| `i(` `i"` `iq` ... | The usual brackets and quotes, also from before the cursor |

Surround (nvim-surround): `ysiw"` surrounds a word with quotes, `cs"'` changes them, `ds"` deletes them. Exchange (vim-exchange): `cx` on one piece of text, then `cx` on another, swaps them.

### Completion

| Keys | Action |
| --- | --- |
| `Ctrl+y` | Accept the selected item (`Enter` doesn't accept) |
| `Ctrl+n` / `Ctrl+p` | Next / previous item |
| `Alt+1…9` | Accept item 1–9 (the menu numbers them) |
| `Ctrl+Space` | Open the menu |
| `Ctrl+e` | Close the menu |

### Git

| Keys | Action |
| --- | --- |
| `Space gi` | Git status (fugitive): `s` stages, `u` unstages, `cc` commits |
| `Space gp` | Push |
| `Space gS` | Git status in a picker |
| `Space gd` / `Space gf` | Diff the working tree / history of the current file (diffview) |
| `Space gl` | Find commits that added or removed a string |
| `]h` / `[h` | Next / previous changed hunk |
| `Space gs` / `Space gr` / `Space gh` | Stage / reset / preview the hunk |
| `Space gb` | Blame the line |
| `gh` / `gl` | In a merge conflict, take the left / right side |

### Debugging (Python)

Install the adapter first with `:MasonInstall debugpy`.

| Keys | Action |
| --- | --- |
| `Space db` | Toggle breakpoint |
| `Space dc` | Start / continue |
| `Space dn` / `Space di` / `Space do` | Step over / into / out |
| `Space dh` | Show the value under the cursor |
| `Space dr` | Toggle the REPL |
| `Space dq` | Stop |

### AI (Claude Code)

Runs the `claude` CLI in a split, using your Claude subscription. Log in once with `claude` in a terminal.

| Keys | Action |
| --- | --- |
| `Space ac` | Toggle the Claude window |
| `Space af` | Focus the Claude window |
| `Space ar` | Resume a past session |
| `Space aC` | Continue the last session |
| `Space am` | Pick the model |
| `Space ab` | Add the current file to the context |
| `Space as` in visual mode | Send the selection to Claude |
| `Space as` in a file explorer | Add the file under the cursor to the context |
| `Space aa` / `Space ad` | Accept / reject the proposed diff |
| `:w` / `:q` in a diff | Accept / reject it, after any edits of your own |
| `Tab` in the Claude window | Leave it and go to the next window |
| `Ctrl+\ Ctrl+n` | Leave terminal mode in the Claude window |

### Markdown

| Keys | Action |
| --- | --- |
| `Space 1…4` | New heading `#` to `####` |
| `Space pf` | New checkbox `- [ ]` |
| `Space pc` | Paste inside a code block (in visual mode, wrap the selection in one) |
| `Space pi` | Paste inside backticks |
| `Space pa` | Turn the word or selection into an anchor link |
| `Space rb` | Remove `*` from the line or selection |
| `Space um` | Toggle rendered Markdown (off by default) |

### Toggles

| Keys | Toggles |
| --- | --- |
| `Space us` / `Space uw` | Spell check / line wrap |
| `Space ul` / `Space uL` | Line numbers / relative numbers |
| `Space ud` / `Space uh` | Diagnostics / inlay hints |
| `Space ug` | Indent guides |
| `Space uz` / `Space uZ` / `Space uD` | Zen mode / zoom the window / dim inactive code |
| `Space uT` | Treesitter highlighting |

### tmux and plugins

| Keys | Action |
| --- | --- |
| `Ctrl+f` | tmux-sessionizer in a new tmux window |
| `Space tw` | New tmux window in the current file's folder |
| `Space L` | Plugin manager (lazy.nvim) |
| `Space U` | Update plugins |

## Commands

| Command | What it does |
| --- | --- |
| `:checkhealth` | Find setup problems |
| `:Mason` | Install language servers, formatters and linters |
| `:ConformInfo` | Show which formatters run on the file |
| `:Trouble diagnostics` | List every diagnostic |
| `:TodoTrouble` | List `TODO`, `FIXME` ... comments |
| `:CsvViewToggle` | Show a CSV as aligned columns |
| `:TSUpdate` | Update treesitter parsers |

## How the config is organized

- `init.lua` sets `Space` as leader and loads the files below.
- `lua/config/options.lua`: editor options (2-space indent, relative numbers, persistent undo, system clipboard, smart case search).
- `lua/config/keymaps.lua`: keybindings that don't belong to a plugin.
- `lua/config/lazy.lua`: sets up lazy.nvim, which loads every file in `lua/plugins/`.
- `lua/plugins/*.lua`: one file per area (lsp, completion, git, navigation, ...). Each plugin's keybindings are next to it.
- `lazy-lock.json`: the plugin versions. `Space U` updates it, so commit it after updating.
- `snippets/`: custom snippets, used with those from friendly-snippets.
