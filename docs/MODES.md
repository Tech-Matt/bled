# What Bled adds to Vim

Everything here sits on top of the normal Vim keys and works with counts, `.`, `u`, registers and macros.

## Hunt: `Space h`

Marks every match of the word under the cursor, or of the selection, as prey. You decide one by one, and
everything you took gets a cursor.

| Key | |
|---|---|
| `n` | takes this one and goes to the next |
| `x` | skips it |
| `a` | takes all that are left |
| `j` `k` | go on or back without deciding |
| `u` | takes back the last decision |
| Enter | ends the hunt |
| Escape | ends it without cursors |
| anything else | ends the hunt and runs on all cursors, like `ciw` |

From a word it only finds whole words, and from a selection it finds that text anywhere. If you took
nothing, you get the one you were looking at. There's room for 2,000 matches, the nearest ones after the
cursor first. Escape brings many cursors back to one.

## Vein: `Space v`

Selects the block of code the cursor is on. `k` goes out to the block around it, `j` in, and `h` and `l`
to the ones before and after. After `k`, `j` goes back where you came from. It's a normal selection,
so `d`, `c`, `y` and `>` do what they always do, and any other motion turns it into an ordinary one.

A block is a line and everything indented under it, up to the bracket or `else` that closes it.
Comment lines in a row are one block. Inside a line, `j` goes into the brackets. There's no syntax
tree behind it, so code with odd indentation gives odd blocks.

After a Vein command, `.` takes the block at the cursor, however long it is.

## Aim

Stop for 0.2 s after an operator like `d` or `2c`, and the places it can reach show the key that goes
there. After `di` or `ca`, it's the text objects. If you type on without stopping, you'll never see it.

When two keys lead to the same place, the more common one is shown. In files over 1 MB, the hints that would
need a search through the whole file (`%`, `n` and the brackets) are left out.

## Fresh blood

What you just changed is bright red and dries in four steps: after 1.5, 3, 5 and 8 seconds. A red mark at
the left edge shows the line, also when something was only deleted. Undo and changes brought back
after a crash count too.

`]w` and `[w` go to the next and previous change, also long after it's dry, and around the end of the
file. They're motions, so `d]w` works.

## Pulse

The `♥` in the bar is the time from your last key to its frame.
