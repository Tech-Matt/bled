# Menus, files, panes and settings

## Finding your way around

The first time Bled starts, it offers a tour: 19 small steps in a practice file, each done by doing it. Alt-N
goes on, Alt-B goes back and Alt-X leaves, and nothing in the practice file is kept. `Space ?`, F1 or `:tour`
starts it again.

| Key | |
|---|---|
| F10 | opens the menus. Arrows or `h j k l` move, Enter picks, Escape closes |
| `Space p` or Ctrl-Shift-P | every command, found by a few letters of its name |
| `Space ,` or Ctrl-, | the options |
| Ctrl-S | saves |
| Ctrl-Shift-F, Ctrl-Shift-E | text search, folder tree |
| Ctrl +, Ctrl -, Ctrl 0 | bigger, smaller, normal text |

The menus show the key for everything, so you can start with the mouse and stop needing it. The buttons on
the right are the tree, text search, split, commands, the blood, the agent ([AGENTS.md](AGENTS.md)) and options. In the bottom bar, the indentation, the
language and the position can be clicked. The options change `config.toml` for you and leave the rest of that
file alone, comments included.

The start screen draws a new picture 28 times a second. It rests half a minute after the last key or
mouse move and while another window has the keyboard, and then it draws nothing at all. `animation = false`
keeps it still.

## The blood

The cursor, selections and matches look printed, with ink that didn't quite stay inside the lines. The cursor
drips while you think, a jump leaves a trail, and what you cut splatters.

The drop in the toolbar, `Space B` or `:blood` turns all of it off and on again. The second page of the
options (`Space ,`, then Tab) has a line for each part:

| Setting | |
|---|---|
| `blood` | the switch for everything |
| `cursor` | `"ink"`, `"heart"` or `"plain"` |
| `cursor_trail`, `splatter` | the trail and the splashes |
| `selection`, `matches` | `"ink"` with black letters, `"soft"` with the colours of the code, or `"plain"` |
| `gore` | how much of it, from 1 to 3 |
| `cursor_seconds` | how long the cursor goes on moving after the last key. 0 keeps everything still |
| `fresh_blood` | what you just changed shows in red |
| `animation` | the start screen moves |

## Opening a project

`bled FOLDER` opens a folder with its tree. `bled FILE` opens one file, and the project is the folder with
`.git` around it, or else the folder it's in.

| Key | |
|---|---|
| `Space f` | finds a file by a few letters of its path |
| `Space /` | finds text in every file, with the same patterns as `/` |
| `Space *` | the same, for the word under the cursor or the selection |
| `Space b` | the open files |
| `Space e` | shows or hides the tree |

In those lists, Enter opens, Ctrl-V opens beside, Ctrl-S opens below, arrows or Ctrl-N and Ctrl-P move, and
Escape closes. After a text search, `n` goes on to the next match in that file.

What git ignores isn't found. The search also skips files that aren't text and files over 20 MB, and it stops
at 2000 lines, or 200 in one file. It looks at what's saved, not at changes you haven't saved yet.

In the tree, `j k g G` move, `l` or Enter opens, `h` closes a folder, `s` and Ctrl-V open in a split, `R`
reads the folder again, and `q` or Escape goes back to the text.

## Tabs and panes

| Key | Command | |
|---|---|---|
| `gt` `gT` `3gt` | `:tabn` `:tabp` | next, previous, third file |
| | `:e NAME` | opens a file, or goes to it if it's open |
| `Space x` | `:bd` | closes the file. So does its cross, or a click with the middle button |
| `Ctrl-W v` | `:vs [NAME]` | splits side by side |
| `Ctrl-W s` | `:sp [NAME]` | splits one above the other |
| `Ctrl-W h j k l` | | goes to the pane on that side, or to the tree |
| `Ctrl-W w` | | goes to the next pane |
| `Ctrl-W c` `Ctrl-W o` | `:clo` `:on` | closes this pane, or all the others |

`:q` closes the pane if there are several, and otherwise the file. `:wa`, `:wqa` and `:qa` are for all files.

One tab is one file here, not a layout of windows like in Vim. All panes share the same tabs. Two panes can
show the same file: they share the text and undo, and each has its own cursor and place.

## What's different from the last commit

Next to the line numbers there's a strip of colour for every line that isn't as it was in the last git commit:
teal for new lines, gold for changed ones, and a short red dash where lines are gone. What you're typing is still
red there, and dries into the colour of its mark.

| Key | |
|---|---|
| `]c` `[c` | next and previous change |
| `Space g` | shows what was there before. So does a click on the mark |
| `Space u` | puts that back. `u` takes it back again |

After a commit the marks go away by themselves. Bled needs the `git` program for this, and files over 2 MB don't
get marks. A file that was never committed doesn't have any either.

## When something else changes a file

Bled looks at the open files once a second. A file without unsaved changes is loaded again, the parts that
changed show up as fresh blood, and `u` brings the old text back. With unsaved changes it only tells you:
`:w!` keeps yours, `:e!` takes the other one.

## Settings

`:config` opens `~/.config/bled/config.toml`. If it doesn't exist yet, it starts with a list of every
setting. Saving it puts it to work at once. A mistake costs you only the line it's in, unless the file
isn't TOML any more. Then nothing in it counts.

```toml
font = "JetBrains Mono"
font_size = 14
tab = 4            # for files that don't show how they're indented
spaces = true
aim = true         # the hints after d, c or y
aim_delay = 200    # milliseconds until they appear
fresh_blood = true
toolbar = true     # F10 opens the menus even without it
line_numbers = "on"  # or "relative", or "off"
animation = true   # the start screen

code_help = true   # see CODE.md
suggestions = true # while you type
git_marks = true

[colors]
keyword = "#ff4d4d"

[keys]             # normal mode
"ctrl-s" = ":w<Enter>"
"<Space>w" = ":w<Enter>"

[keys.insert]
"jk" = "<Esc>"

[keys.visual]
"ctrl-c" = '"+y'
```

- What a key types isn't looked up again, so your keys can't go around in circles.
- Your keys only count when no other command is waiting for its next key.
- `jk` shows the j at once and takes it back when the k comes within 0.3 s. That only works for letters.
- Colours: `background text keyword type string function number comment punctuation cursor line selection
  edge bar bar_insert bar_visual bar_text match match_now aim aim_text fresh line_number line_number_now
  error error_text warning
  added changed removed`.

## Not there yet

- Making, renaming and deleting files in the tree. `:w NAME` makes a new one.
- Resizing panes, replacing in all files, and remembering what was open last time.
- The search doesn't see unsaved changes.
