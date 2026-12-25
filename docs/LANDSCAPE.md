# Other editors written in Blood

We look again after every milestone. Blood is only days old in public, so this changes daily.
"No licence" means all rights reserved: read those projects, but don't copy from them.

## 2026-12-25, after M5

Still nobody else with a GPU-drawn, Vim-style editor on Linux. hema moves fastest: today it got terminal
tabs, a preview for Markdown with pictures, and one bar for title, menu and tabs. It's still for Windows only. Fleam works
on its debugger. typo now has settings that change while you type.

There are several language servers and plugins for Blood in other editors by now. One of them,
[shardmods/blood-editor-tools](https://github.com/shardmods/blood-editor-tools), is a server that runs
next to `blood lsp`, which is the same answer we came to with our own index of names.

## 2026-12-25, before M5

One we'd missed since the start, because its name and description say so little:
[anartz/Blood-Ide](https://github.com/anartz/Blood-Ide), called **Fleam** (GPL-3.0). It's an IDE for Blood
with a window of its own on Linux, Windows and Mac, and downloads for all three. It already has
what M5 is about: errors while you write, completion, go to definition and rename, all from `blood lsp`,
plus a debugger. It has no Vim keys and is only about Blood. So we aren't the only one with a window on
Linux any more, only the one with Vim's grammar and the modes on top. The licence means we can't
copy its code.

Two things its README says about `blood lsp` that matter for M5: it can take 900 MB of memory in a
big project, and it can't list where a name is used or go into Blood's own library.

hema now has an installer and sessions, and is still for Windows only. typo has releases for Linux and
macOS, and is still in the terminal.

## 2026-12-25, after M4

No new code editors. Blood is getting plenty of Mac apps and Markdown editors, but on Linux the ones for
code are still in the terminal or drawn by GTK. bloody now looks more like us, with a styled bar, tabs and
a themed picker. hema got go to definition. aallam/intellij-blood brings Blood to JetBrains IDEs, which is
worth a look when we do LSP.

## 2026-12-25, after M3

One we'd missed: [ruben-salas20/bemd](https://github.com/ruben-salas20/bemd) (MIT), a Markdown editor for
Linux on SDL3, Pango and Cairo. It's the closest in looks and in care for speed: crimson on black, drops
of blood while you type, and 0.18 ms per key. It isn't for code and has no Vim keys, as far as its README
says. bloody, a modal terminal editor, now has splits, a finder and a first LSP client. We found nobody
else with anything like Hunt, Vein, Aim or Fresh blood.

## 2026-12-25, after M2

Still no other GPU-drawn, Vim-style editor on Linux, and no new editors since this afternoon. hema
(still Windows only) and typo (still a terminal editor) are the ones moving. typo now builds for macOS
and has live settings and releases. marrow turns out to be older than Blood: it was rewritten from Rust.

## 2026-12-25, after M1

No new editors since this morning. hema, typo and marrow are all still changing daily: hema got atomic
saves and crash recovery, and typo got more work on several cursors and text objects, and notes on
being ready for a GUI. That makes typo the one to watch for a window on Linux.

## 2026-12-25, after M0

| Project | What it is | Licence | How close |
|---|---|---|---|
| [kapraran/hema](https://github.com/kapraran/hema) | Native GPU editor, **Windows only**: splits, tabs, fuzzy finder, find in files, multiple cursors, Git gutter, 35 languages, agent CLI | MIT | **Closest.** Calls itself "stupidly fast", named after blood, crimson logo. Not modal |
| [crpier/marrow](https://github.com/crpier/marrow) | Terminal, modal, many Vim-style workflows with a scripted check for each | none | **Most complete modal one** |
| [matt4885/typo](https://github.com/matt4885/typo) | Terminal, Emacs keys, B-tree rope, LSP | none | Strong engine, mentions GUI plans |
| [harciufff/bloody](https://github.com/harciufff/bloody) | Terminal, Vim-style, one red and black theme, LSP diagnostics | none | Same look and keys, no window |
| [kulmicas/bleedhix](https://github.com/kulmicas/bleedhix) | Terminal, modal, Helix keys, red theme | MPL-2.0 | Same spirit, no window |
| [GridShift-Software/aorta](https://github.com/GridShift-Software/aorta) | Desktop editor drawn by GTK, with `blood lsp` | none | Native window, not modal |
| [msalexms/blood-edit](https://github.com/msalexms/blood-edit), [blood-editor](https://github.com/msalexms/blood-editor) | Terminal editor for huge files, and its headless core | MIT | Low |
| [aoprisan/stafr](https://github.com/aoprisan/stafr) | Terminal editor widget | MIT | Low |

What this means for us:

- Nobody else has a GPU-drawn, Vim-style editor on Linux.
- "Stupidly fast", the blood name and the red look are all taken, by hema, bloody and bleedhix. What
  sets Bled apart is the modes (Aim, Hunt, Vein, Fresh blood) and latency you can see.
- hema is new today and already does most of what we planned for v1, on Windows. If it comes to
  Linux, it's the one to beat.
