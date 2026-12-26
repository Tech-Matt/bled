# What Bled adds to Vim

These all work together with counts, `.`, `u`, registers and macros.

## Hunt: `Space h`

Finds every match of the word under the cursor, or of the selected text. Go through them, take the ones you want,
and each of those gets its own cursor.

| Key | |
|---|---|
| `n` | take this match and go to the next |
| `x` | skip it |
| `a` | take all the remaining ones |
| `j` `k` | next and previous match, without choosing |
| `u` | undo the last choice |
| Enter | finish |
| Escape | cancel |
| anything else | finish, and run that command on all cursors, for example `ciw` |

On a word, Hunt only matches whole words. With a selection it matches the text anywhere. If you finish without
taking anything, you get a cursor on the current match. The limit is 2,000 matches, starting from the cursor. Press
Escape to go back to a single cursor.

## Vein: `Space v`

Selects the block of code at the cursor. `k` selects the surrounding block and `j` goes back in. `h` and `l` select
the previous and next block. `d`, `c`, `y` and `>` work as on any selection, and any other motion turns it into an
ordinary visual selection.

A block is a line plus everything indented under it, up to the closing bracket or `else`. Consecutive comment lines
count as one block. Within a single line, `j` selects what's inside the brackets. Vein goes by indentation and not by a
syntax tree, so it gets confused by badly indented code.

`.` repeats a Vein command on the block at the cursor, even if that block is longer or shorter.

## Aim

Pause for 0.2 seconds after an operator like `d` or `2c`, and Bled labels the places you can reach with the key for
each one. After `di` or `ca` it labels the text objects. If you type without pausing, no labels appear.

If two keys lead to the same place, you see the more common one. In files over 1 MB there are no labels for `%`, `n`
and brackets, because finding those can mean searching the whole file.

## Fresh blood

Text you just changed is bright red and fades in four steps, after 1.5, 3, 5 and 8 seconds. A red mark at the left
edge shows the changed line, even if you only deleted something. Undo and changes recovered after a crash show up too.

`]w` and `[w` jump to the next and previous change, including ones that have already faded, and wrap around at the end
of the file. They're motions, so `d]w` works.

## Pulse

The `♥` in the status bar shows the time from your last key press to the frame it produced.
