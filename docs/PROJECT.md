# Files, panes and settings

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
| | `:bd` | closes the file |
| `Ctrl-W v` | `:vs [NAME]` | splits side by side |
| `Ctrl-W s` | `:sp [NAME]` | splits one above the other |
| `Ctrl-W h j k l` | | goes to the pane on that side, or to the tree |
| `Ctrl-W w` | | goes to the next pane |
| `Ctrl-W c` `Ctrl-W o` | `:clo` `:on` | closes this pane, or all the others |

`:q` closes the pane if there are several, and otherwise the file. `:wa`, `:wqa` and `:qa` are for all files.

One tab is one file here, not a layout of windows like in Vim. All panes share the same tabs. Two panes can
show the same file: they share the text and undo, and each has its own cursor and place.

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
aim_delay = 200    # milliseconds until the hints appear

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
  edge bar bar_insert bar_visual bar_text match match_now aim aim_text fresh line_number line_number_now`.

## Not there yet

- Making, renaming and deleting files in the tree. `:w NAME` makes a new one.
- Resizing panes, replacing in all files, and remembering what was open last time.
- The search doesn't see unsaved changes.
