# Menus, files, panes and settings

## Finding your way around

When you start Bled, it offers a tour: short exercises in a practice file that's thrown away afterwards. The question
also lets you choose between Vim's keys and the usual shortcuts, and the tour is about the ones you chose. Each step
shows the keys to press and marks the place it's about. Alt-N goes to the next step, Alt-B back, and Alt-X quits.

Bled asks at every start. "Don't ask again" stops that, and so does the options panel or `tour = false` in the settings.
`Space ?`, F1 or `:tour` starts the tour at any time.

| Key | |
|---|---|
| F10 | opens the menus. Arrows or `h j k l` move, Enter picks, Escape closes |
| `Space p` or Ctrl-Shift-P | every command, found by a few letters of its name |
| `Space ,` or Ctrl-, | the options |
| Ctrl-S | saves |
| Ctrl-Shift-F, Ctrl-Shift-E | text search, folder tree |
| Ctrl +, Ctrl -, Ctrl 0 | bigger, smaller, normal text |

The menus show the shortcut for every command. The toolbar buttons on the right are, in order: file tree, text
search, split, commands, blood effects, agent ([AGENTS.md](AGENTS.md)) and options. In the status bar you can click
the indentation, the language and the cursor position. Changing an option edits `config.toml` and keeps the rest of
the file as it is, comments included.

The start screen is animated at 28 frames per second. It stops 30 seconds after your last key press or mouse
movement, and whenever another window has focus. `animation = false` turns the animation off.

## Without Vim's keys

The first line in the options switches Vim's keys off. So does `:vim`, the Modes menu, or `vim_keys = false` in the
settings. Letters are then typed, and the rest works like in most editors:

| Keys | |
|---|---|
| Shift with an arrow, Home or End | selects. With Ctrl it goes by words |
| `Ctrl-C`, `Ctrl-X`, `Ctrl-V` | copy, cut and paste. With nothing selected they take the whole line |
| `Ctrl-Z`, `Ctrl-Y` | undo and redo |
| `Ctrl-F`, `F3`, `Ctrl-H` | find, find the next one, replace |
| `Ctrl-D` | selects the word, and then the next place with the same text too |
| `Ctrl-Shift-L`, `Ctrl-Shift-H` | selects every place with this word, or lets you pick them (Hunt) |
| `Ctrl-B`, then the arrows | selects blocks of code (Vein) |
| `Tab`, `Shift-Tab` | indent the selected lines, or take a level away |
| `Alt-Up`, `Alt-Down` | moves the line. With Shift too it makes a copy, and with Ctrl it adds a cursor |
| `Ctrl-P`, `Ctrl-O`, `Ctrl-E` | find a file, open a folder, list the open files |
| `Ctrl-G` | goes to a line. Any command that starts with `:` works there too, without the `:` |
| `F12`, `Shift-F12`, `F2`, `Ctrl-K` | definition, everywhere it's used, rename, what this is |

On a Mac it's Command instead of Ctrl, and Option with the arrows goes by words. The menus show these shortcuts too.
Macros and Aim need Vim's keys, and so do your own keys from `[keys]`.

A double click selects a word and a third click the line, with or without Vim's keys.

## The blood

The cursor, selections and search matches are drawn like smudged ink. The cursor drips when you stop typing, long
jumps leave a trail, and deleted text splatters.

Click the drop in the toolbar, press `Space B` or type `:blood` to turn everything off or on. You can also change
each effect on the second page of the options (`Space ,`, then Tab):

| Setting | |
|---|---|
| `blood` | turns all effects on or off |
| `cursor` | `"ink"`, `"heart"` or `"plain"` |
| `cursor_trail`, `splatter` | the trail after a jump, and the splatter when you delete |
| `selection`, `matches` | `"ink"` with black letters, `"soft"` with the colours of the code, or `"plain"` |
| `gore` | how much blood, from 1 to 3 |
| `cursor_seconds` | how long the cursor keeps moving after the last key. 0 turns the movement off |
| `fresh_blood` | shows recent changes in red |
| `animation` | animates the start screen |

## Opening a project

`bled FOLDER` opens a folder and shows its file tree. `bled FILE` opens a single file. Its project is then the git
repository it belongs to, or its folder if there isn't one.

To switch projects inside Bled, press `Space o` or use the File menu. A box shows the folders next to your project.
Enter goes into a folder, Backspace goes up, and the first line opens the folder you're in as the project. You can also
type or paste a path like `~/code/`, and pick a single file. `Space O` lists the projects you had open before.

Opening another project closes the files of the old one, except those with unsaved changes. The agent starts a new
conversation in the new folder.

| Key | |
|---|---|
| `Space o`, `:open` | opens a folder or a file from anywhere |
| `Space O`, `:recent` | opens a recent project |
| `Space f` | finds a file by a few letters of its path |
| `Space /` | finds text in every file, with the same patterns as `/` |
| `Space *` | the same, for the word under the cursor or the selection |
| `Space b` | the open files |
| `Space e` | shows or hides the tree |

In these lists, Enter opens the selected entry, Ctrl-V opens it to the side and Ctrl-S below. Move with the arrows
or Ctrl-N and Ctrl-P, and close with Escape. After a text search, `n` jumps to the next match in that file.

Files ignored by git are left out. Text search also skips binary files and files over 20 MB, and stops after 2,000
lines in total or 200 per file. It searches the files on disk, so unsaved changes aren't included.

In the tree, `j k g G` move, `l` or Enter opens, `h` closes a folder, `s` and Ctrl-V open in a split, `R`
refreshes, and `q` or Escape goes back to the text.

## Tabs and panes

| Key | Command | |
|---|---|---|
| `gt` `gT` `3gt` | `:tabn` `:tabp` | next, previous, third file |
| | `:e NAME` | opens a file, or goes to it if it's open |
| `Space x` | `:bd` | closes the file. You can also click the × on its tab, or middle-click the tab |
| `Ctrl-W v` | `:vs [NAME]` | splits side by side |
| `Ctrl-W s` | `:sp [NAME]` | splits one above the other |
| `Ctrl-W h j k l` | | goes to the pane on that side, or to the tree |
| `Ctrl-W w` | | goes to the next pane |
| `Ctrl-W <` `>` `-` `+` | | makes this pane narrower, wider, lower or higher. `10 Ctrl-W >` does ten steps |
| `Ctrl-W =` | | makes all panes the same size |
| `Ctrl-W c` `Ctrl-W o` | `:clo` `:on` | closes this pane, or all the others |

You can also drag the edge between two panes with the mouse, and the edge of the file tree or the agent panel. A double
click puts an edge back in the middle, or gives a panel its normal width. Bled remembers the width of the tree and of the
agent panel, as `tree_width` and `agent_width` in the settings.

`:q` closes the current pane, or the file if there's only one pane. `:wa`, `:wqa` and `:qa` apply to all files.

Unlike in Vim, a tab is a file and not a window layout, and all panes share the same tabs. If two panes show the same
file, they share its text and undo history, but each has its own cursor and scroll position.

## Git marks

A coloured strip next to the line numbers marks lines that differ from the last git commit: teal for new lines, gold
for changed ones, and a short red dash where lines were deleted. Lines you've just edited are red first.

| Key | |
|---|---|
| `]c` `[c` | next and previous change |
| `Space g`, or click the mark | shows the old version |
| `Space u` | restores the old version. `u` undoes that |

The marks disappear when you commit. They need the `git` program, and they don't show in files over 2 MB or files
that were never committed.

## Files changed by other programs

Bled checks your open files once a second. If a file changed on disk and you have no unsaved changes, Bled reloads
it and shows what's different as fresh blood. `u` undoes the reload. If you do have unsaved changes, you get to
choose: `:w!` keeps your version, `:e!` loads the one on disk.

## Settings

`:config` opens `~/.config/bled/config.toml`, or creates it with a list of all settings. Changes apply as soon as you
save. If a line has a mistake, Bled skips that line. If the file isn't valid TOML at all, Bled uses the defaults.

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

- Mappings aren't recursive, like `noremap` in Vim.
- Your mappings don't apply while another command is waiting for its next key.
- With `jk`, the j appears right away and is removed if you press k within 0.3 seconds. This only works with letters.
- Colours: `background text keyword type string function number comment punctuation cursor line selection
  edge bar bar_insert bar_visual bar_text match match_now aim aim_text fresh line_number line_number_now
  error error_text warning
  added changed removed`.

## Markdown

Markdown files have colours, and blocks of code in them get the colours of their own language. `Space m` or `:preview`
shows the page beside the text (Ctrl-Shift-M without Vim's keys), and so does the Preview button at the top. It changes
while you type and scrolls along with you. In a narrow window it takes the place of the text, and the button is only a
picture of a page.

Formulas in LaTeX show as signs: `$\alpha^2 \le x_1$` becomes α² ≤ x₁. The preview knows `$...$`, `$$...$$`, `\(...\)` and
`\[...\]`. A formula on its own lines can have fractions with a bar, matrices and cases. Commands Bled doesn't know stay as
you wrote them, and bold letters and the arrow of a `\vec` are left out.

Click a link in the preview to go to a heading, open a file, or open a web page in your browser. To scroll with the
keys, go there with `Ctrl-W l`. Then `j`, `k`, Ctrl-D, Ctrl-U, `g` and `G` work, and Escape closes the preview.

Pictures only show their description for now. A file over 1 MB has no preview.

## Not there yet

- Creating, renaming and deleting files in the tree. `:w NAME` creates a new file.
- Replacing in all files, and restoring your last session.
- Searching unsaved changes.
