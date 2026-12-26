# How much Vim is in Bled

`tools/vim-check` runs random key sequences in Bled and in Neovim, and compares the text, the cursor, the mode and the
unnamed register. 98 to 99 out of 100 give the same result. Those are saved in `bled/vim/corpus.txt`, so `blood test`
can check them without Neovim.

See [MODES.md](MODES.md) for what Bled adds to Vim, and [PROJECT.md](PROJECT.md) for files, panes and settings.

## What works

- **Modes:** normal, insert, replace, and visual by character, line and block.
- **Operators:** `d c y > < gu gU g~`, with counts, doubled, and with `v` or `V` in between.
- **Motions:** `h j k l 0 ^ $ | g_ w W e E b B ge gE f F t T ; , % { } gg G + - _`, a count with `%`, and marks.
- **Text objects:** words, brackets, quotes and paragraphs.
- **The rest:** `x X D C s S Y r ~ J gJ p P gp gP . u Ctrl-R g- g+ gv gi gI Ctrl-A Ctrl-X`, registers,
  macros, and in insert mode Ctrl-W, Ctrl-U, Ctrl-R, Ctrl-T and Ctrl-D.
- **Multiple cursors:** everything above works with them.
- **Search:** `/ ? n N * # g* g#`, also after an operator, like `d/foo`. Searches ignore case unless you type a
  capital letter. The view jumps to the first match while you type, and Escape takes you back.
- **View:** `Ctrl-D Ctrl-U Ctrl-F Ctrl-B Ctrl-E Ctrl-Y H M L zz zt zb`, Page Up and Page Down.
- **Commands:** `:w :q :wq :x :wa :wqa :qa :e :sp :vs :bd :grep :config :s :d :y :> :< :u :red :noh :12`, `ZZ` and `ZQ`. Ranges can be numbers,
  `%`, `.`, `$`, `'a`, and `+3` or `-3` after any of those.
- **Clipboard:** `"+` and `"*` are the system clipboard. Ctrl-Shift-C and Ctrl-Shift-V work too.
- **Jumps:** `Ctrl-O` and `Ctrl-I`, also from one file to another, and `gd` and `K`. See [CODE.md](CODE.md).
- **Mouse:** a click moves the cursor, dragging selects, and the wheel scrolls.

## Files

- Saving is atomic: Bled writes a new file, flushes it to disk and renames it over the old one. It follows symlinks
  and keeps permissions and line endings. Hard links break, and the other name keeps the old text.
- `:w` refuses to overwrite a file that another program changed in the meantime. `:w!` overwrites it.
- Unsaved changes are written to `~/.local/state/bled` about five times a second. After a crash, open the same file to
  get them back, and press `u` to see the saved version. A normal exit removes them.
- This doesn't cover new files that were never saved under a name.

## Not there yet

- Sentences (`(`, `)`, `is`), tags (`it`), `=`, `gq`, `!`, digraphs, and Ctrl-O in
  insert mode. Ctrl-A only knows decimal numbers.
- Search offsets like `/foo/e`, and `:g`, `:m`, `:t`, `:r`, `:normal`, `:set`.
- Input methods with a preview, as used for Chinese or Japanese. Dead keys and the compose key work.

## Different on purpose

- Search uses the common regex syntax, `(a|b)+`, instead of Vim's `\(a\|b\)\+`. `\<` and `\>` work as in Vim. If a
  pattern isn't valid, Bled searches for it as plain text.
- `gr` lists references. In Vim it's the virtual replace command.
- `Y` yanks to the end of the line, as in Neovim. In Vim it yanks the whole line.
- Commands that change nothing don't add an undo step. In Neovim some do, like `X` at the start of a line.
- Pasting an empty register over a selection does nothing. Neovim deletes the selection.
- An operator on empty text leaves the registers alone. Neovim sometimes clears them.
- `gU0` at the very start of a file does nothing. Neovim changes the first letter.

## Known differences

- Text objects with a count, like `3daw`, stop at the end of the line instead of going on to the next.
- Extending a selection with a text object (`vaw`, then `aw` again) also stops at the end of the line.
- A block selection that cuts through a tab takes the whole tab. Vim splits it into spaces.
- `.` after a visual change sometimes covers a slightly different amount of text, for example on an empty line or with
  a count.
- Undo sometimes puts the cursor at the start of the line instead of in the middle.
- After a `:` command the cursor sometimes ends up in a different column than in Neovim.
