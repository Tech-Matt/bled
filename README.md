<div align="center">

<img src="docs/media/hero.gif" width="880" alt="Bled starts with its name in liquid blood, finds a file, renames six words at once and changes a string">

# Bled

**A Vim-style code editor that shows where your delete will land.**<br>
Native, drawn by your graphics card, and written in [Blood](https://github.com/anomalyco/blood).

[What's new](#what-vim-doesnt-have) · [Aim](#aim) · [Hunt](#hunt) · [Vein](#vein) · [Fresh blood](#fresh-blood) · [Install](#install) · [How fast?](#how-fast)

</div>

> [!WARNING]
> Bled is very young, and so is the language it's written in. It saves carefully and brings your text back after a
> crash, but keep your work in git.

## What Vim doesn't have

Your fingers already know most of Bled: `ciw`, `.`, macros, registers and counts are all there. These are new, and
they're built in, so there's nothing to set up.

| | In Bled | In plain Vim |
|---|---|---|
| **[Aim](#aim)** | Stop after `d`, and every target shows its key | You count words, or try it and press `u` |
| **[Hunt](#hunt)** | `Space h` picks matches one by one, then you edit them all together | `*`, `cgn`, and then `n` or `.` for each one |
| **[Vein](#vein)** | `Space v`, then `h j k l` walk from block to block | `vi{`, for blocks with brackets around them |
| **[Fresh blood](#fresh-blood)** | New text glows and dries. `]w` jumps to your last changes, and `d]w` works too | `g;` goes back through your changes, but you don't see them |
| **Git marks** | What's new since the last commit, and `Space u` to put a piece back | A plugin |
| **Many cursors** | Up to 2,000, and each one is a full Vim | One, or a block with Ctrl-V |
| **Pulse** | The status bar shows how long your last key took | You have to trust it |

They mix with what you know. After a Hunt, `ciw` or `A;` runs on every match, `.` repeats it, and one `u`
takes it all back.

## Aim

Press `d` and hesitate. Every place you could delete to lights up with the key that takes you there. After `ci` or
`da`, it's the quotes, brackets and paragraphs. If you already know where you're going, just type on and you'll never
see it.

<img src="docs/media/aim.gif" width="880" alt="After d, letters light up on all the places a motion can reach">

## Hunt

`Space h` marks every match of a word as prey. `n` takes one, `x` lets it go, `a` takes the rest. Then all of them get
a real Vim cursor, so `cw`, macros and `.` work on all of them at once.

<img src="docs/media/hunt.gif" width="880" alt="Six matches of a word, one is skipped, and the other five are renamed together">

## Vein

`Space v` moves through blocks of code instead of letters. `k` goes out to the block around you, `j` in, `h` and `l` to
the neighbours. What you're on is a normal selection, so `d`, `y` and `>` do what they always do.

<img src="docs/media/vein.gif" width="880" alt="The selection grows from a line to a loop to a whole function, and moves to the next block">

## Fresh blood

What you just changed is wet and bright red, and dries within a few seconds. In a git project it dries into a mark for
what's new, changed or gone since the last commit. `Space g` shows what was there before, and `Space u` puts it back.

<img src="docs/media/fresh.gif" width="880" alt="A changed number dries, and then the old line is shown and put back">

## And the things you'd expect

- **The Vim you know.** Operators, text objects, registers, macros, marks, block selections. Bled and Neovim get the same
  [random keys](docs/VIM.md) and are compared; they agree on 98 to 99 of 100 sequences.
- **Projects.** A file tree, tabs, splits, a fuzzy file finder and a search through all files.
- **Code help.** Mistakes while you type, suggestions, go to definition, find uses and rename, through the
  [language servers](docs/CODE.md) you already have.
- **Agents.** A panel for Claude, Codex, Gemini and [others](docs/AGENTS.md), with the account you already have and
  your MCP servers. You see every change they ask about before you say yes.
- **Menus and a mouse.** Nobody has to know Vim to find the exit.
- **An off switch.** One click on the drop in the toolbar and all the blood is gone.

## How fast?

| | **Bled** | Neovim 0.13 in Alacritty | Zed 1.33 |
|---|---|---|---|
| From a key to its frame, typically | **0.8 ms** | 2.4 ms | 2.9 ms |
| The slowest 1 key in 100 | **1.7 ms** | 3.1 ms | 3.7 ms |
| From starting it to the first picture | **81 ms** | 92 ms | 241 ms |
| Memory with one file open | **43 MB** | 89 MB | 292 MB |

Measured from the outside and in the same way for everybody: a program presses a key, and the clock stops when the
editor hands its next frame to the desktop. Same file, same window size, empty profiles, no language servers, on a
laptop with a Ryzen 7 6800H and its built-in graphics. `tools/versus/run.sh` does it again on your computer.

What this doesn't tell you: your screen adds its own time, which is the same for all of them and longer than any of
these numbers. Part of Neovim's time belongs to the terminal, and another one may do better. And Zed can do a lot that
Bled can't.

Also: scrolling keeps up with a 165 Hz screen, 100 MB of text load in 0.2 s, and while you do nothing, Bled draws
nothing. The `♥` in the status bar shows the time of your last key, live.

## Install

There's no release yet, so for now you have to [build it](#build-it-yourself). With the first one, this will do on
**Linux** and **macOS**:

```sh
curl -fsSL https://raw.githubusercontent.com/Tech-Matt/blood-text-editor/main/install.sh | sh
```

and this in a PowerShell on **Windows**:

```powershell
irm https://raw.githubusercontent.com/Tech-Matt/blood-text-editor/main/install.ps1 | iex
```

It all goes into your home folder and needs no password. Once a day Bled looks for a newer version and tells you, and
`:update` puts it in place while you go on working. It can also do that by itself, or never look. That's `updates` in
the settings.

| | How well it's tested |
|---|---|
| Linux | Bled is made on it, under Wayland. The installer works on Arch and Ubuntu 22.04 |
| Windows | installs, starts and draws on a real Windows in a test. Nobody has worked with it yet |
| macOS | builds, installs, updates and draws on an Apple chip in a test. Nobody has worked with it yet. Intel Macs don't work |

### Build it yourself

On x86-64 Linux, with `clang`, `curl`, `unzip` and the development packages of Wayland, xkbcommon, xcb, HarfBuzz,
Fontconfig and FreeType:

```sh
tools/setup.sh      # gets the pinned Blood compiler and wgpu-native, into your home folder
export PATH="$HOME/.blood/bin:$PATH" BLOOD_CC="$PWD/tools/wgpu-cc"
blood build bled.main -o build/bled --release
build/bled .
```

For the other systems, see [PLATFORMS.md](docs/PLATFORMS.md).

## First steps

`Space ?` starts a short tour, and you can leave it at any time. After that:

| Key | |
|---|---|
| `Space f` | finds a file |
| `Space /` | finds text in the whole project |
| `Space e` | shows the folder |
| `Space a` | opens the agent panel |
| `Space p` | lists all commands |
| `Space ,` | opens the options |

More in [MODES.md](docs/MODES.md) (what's new compared to Vim), [VIM.md](docs/VIM.md) (what's the same) and
[PROJECT.md](docs/PROJECT.md) (files, panes and settings).

## Licence

Copyright © 2026 Mattia Rizzo (aka Tech-Matt).

Bled is free software under the [GNU General Public License, version 3](LICENSE). You can use, change and share it, and
whoever passes on a version of Bled has to share its source under the same licence.

The parts in `vendor` come from Blood and stay under [their own licence](vendor/LICENSE). Every download comes with the
licences of everything that's in it.
