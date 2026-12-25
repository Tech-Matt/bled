# How much Vim is in Bled

`tools/vim-check` plays random key sequences in Bled and in a real Neovim, and compares the text, the
cursor, the mode and the unnamed register. Between 98 and 99 in 100 come out the same. The ones that do are
saved in `bled/vim/corpus.txt`, so `blood test` checks them without needing Neovim.

What Bled has on top of Vim is in [MODES.md](MODES.md). Files, panes and settings are in
[PROJECT.md](PROJECT.md).

## What works

- **Modes:** normal, insert, replace, and visual by character, line and block.
- **Operators:** `d c y > < gu gU g~`, with counts, doubled, and with `v` or `V` in between.
- **Motions:** `h j k l 0 ^ $ | g_ w W e E b B ge gE f F t T ; , % { } gg G + - _`, a count with `%`, and marks.
- **Text objects:** words, brackets, quotes and paragraphs.
- **The rest:** `x X D C s S Y r ~ J gJ p P gp gP . u Ctrl-R g- g+ gv gi gI Ctrl-A Ctrl-X`, registers,
  macros, and in insert mode Ctrl-W, Ctrl-U, Ctrl-R, Ctrl-T and Ctrl-D.
- All of it works with several cursors.
- **Search:** `/ ? n N * # g* g#`, also after an operator, like `d/foo`. Lower case finds any case, and
  one capital makes it exact. The view jumps to the match while you type, and Escape brings it back.
- **View:** `Ctrl-D Ctrl-U Ctrl-F Ctrl-B Ctrl-E Ctrl-Y H M L zz zt zb`, Page Up and Page Down.
- **Commands:** `:w :q :wq :x :wa :wqa :qa :e :sp :vs :bd :grep :config :s :d :y :> :< :u :red :noh :12`, `ZZ` and `ZQ`. Ranges can be numbers,
  `%`, `.`, `$`, `'a`, and `+3` or `-3` after any of those.
- **Clipboard:** `"+` and `"*` are the system clipboard. Ctrl-Shift-C and Ctrl-Shift-V work too.
- **Jumps:** `Ctrl-O` and `Ctrl-I`, also from one file to another, and `gd` and `K`. See [CODE.md](CODE.md).
- **Mouse:** a click moves the cursor, dragging selects, and the wheel scrolls.

## Files

- Saving writes a new file next to the old one, flushes it to the disk and then swaps the names. Links
  are followed, and permissions and line endings stay the way they were. A hard link is cut: the other
  name keeps the old text.
- `:w` refuses if something else changed the file in the meantime. `:w!` writes anyway.
- Unsaved changes go to `~/.local/state/bled` about five times a second. After a crash, open the same
  file and they're back, with `u` to see the file as it was saved. A normal exit removes them.
- A text that never had a name isn't protected like that.

## Not there yet

- Sentences (`(`, `)`, `is`), tags (`it`), `=`, `gq`, `!`, digraphs, and Ctrl-O in
  insert mode. Ctrl-A only knows decimal numbers.
- Offsets behind a search, like `/foo/e`, and `:g`, `:m`, `:t`, `:r`, `:normal`, `:set`.
- Input methods that show text before it's final. Accents with a dead or compose key work.

## Different on purpose

- Search patterns are written like in most programming languages, `(a|b)+`, not like in Vim, `\(a\|b\)\+`.
  Only `\<` and `\>` are taken from Vim. A pattern with a mistake in it is searched for as plain text.
- `gr` lists where something is used. In Vim it replaces a letter without moving what's behind a tab.
- `Y` yanks to the end of the line, as in Neovim. In Vim it yanks the whole line.
- A command that changed nothing isn't a step to undo. In Neovim, `X` at the start of a line is.
- Pasting an empty register over a selection does nothing. Neovim deletes the selection.
- An operator over nothing leaves the registers alone. Neovim sometimes empties them.
- `gU0` at the very start of a file does nothing. Neovim changes the first letter.

## Different, and maybe worth changing

- Text objects with a count, like `3daw`, stop at the end of the line instead of going on to the next.
- Stretching a selection with a text object (`vaw` and then `aw` again) also stops at the end of the
  line.
- A block that runs through a tab takes the whole tab. Vim cuts it into spaces.
- `.` after a visual change sometimes takes a slightly different amount of text, for example on an
  empty line or with a count. Vim's own rules for this are hard to predict.
- Undo sometimes puts the cursor at the start of the line instead of in the middle.
- After a `:` command the cursor is sometimes in another column than in Neovim.
