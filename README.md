<div align="center">

<img src="docs/media/hero.gif" width="880" alt="Bled starts with its name in liquid blood, finds a file, renames six words at once and changes a string">

# Bled

**A stupidly fast text editor built in [Blood](https://github.com/anomalyco/blood).**<br>
Native, drawn on the GPU, with Vim keys if you want them.

[What's different](#whats-different-from-vim) · [Aim](#aim) · [Hunt](#hunt) · [Vein](#vein) · [Fresh blood](#fresh-blood) · [Install](#install) · [How fast?](#how-fast) · [Roadmap](ROADMAP.md) · [Web page](https://tech-matt.github.io/bled/)

</div>

> [!WARNING]
> Bled is new, and so is Blood, the language it's written in. Expect bugs. Unsaved changes to a file survive a crash,
> but keep your work in git anyway.

## What's different from Vim

`ciw`, `.`, macros, registers and counts work the way you're used to. Bled adds a few things that can help you:

| | What it does | What it's good for |
|---|---|---|
| **[Aim](#aim)** | Pause after `d` to see where every motion would land | You don't have to count words |
| **[Hunt](#hunt)** | `Space h`, pick the matches you want, edit them all at once | Renaming something in a few places, but not in all of them |
| **[Vein](#vein)** | `Space v`, then `h j k l` to select blocks of code | Moving, copying or deleting a whole loop or function |
| **[Fresh blood](#fresh-blood)** | Recent changes are red. `]w` jumps between them, and `d]w` works | Finding your way back to what you just changed |
| **Git marks** | Mark the lines that changed since the last commit | Looking at the old version, and restoring it with `Space u` |
| **Multiple cursors** | Up to 2,000, all with the full set of Vim commands | Making the same edit in many places |
| **Pulse** | The status bar shows how long your last key took | Seeing if something makes Bled slow |

They combine with normal Vim commands. After a Hunt, `ciw` or `A;` runs on every match, `.` repeats it, and a single `u`
undoes it.

## Aim

Press `d` and wait 0.2 seconds. Bled labels each place you could delete to with the key that gets you there. After `ci`
or `da` it labels quotes, brackets and paragraphs instead. If you type without pausing, the labels never show up.

<img src="docs/media/aim.gif" width="880" alt="After d, letters light up on all the places a motion can reach">

## Hunt

`Space h` finds every match of the word under the cursor. `n` takes a match, `x` skips it and `a` takes the rest. Each
one you took gets its own Vim cursor, so `cw`, macros and `.` run on all of them.

<img src="docs/media/hunt.gif" width="880" alt="Six matches of a word, one is skipped, and the other five are renamed together">

## Vein

`Space v` selects the block of code you're in. `k` grows the selection to the surrounding block, `j` goes back in, and
`h` and `l` move to the previous and next block. It's a regular visual selection, so `d`, `y` and `>` work on it.

<img src="docs/media/vein.gif" width="880" alt="The selection grows from a line to a loop to a whole function, and moves to the next block">

## Fresh blood

Text you just changed is bright red and fades to its normal colour over 8 seconds. In a git project, a mark in the
margin stays until you commit. `Space g` shows the old version of a change and `Space u` restores it.

<img src="docs/media/fresh.gif" width="880" alt="A changed number dries, and then the old line is shown and put back">

## Everything else

- **Vim compatibility.** Operators, text objects, registers, macros, marks and block selections. I run random key
  sequences through Bled and Neovim and compare the results. [98 to 99 out of 100 match](docs/VIM.md).
- **Projects.** File tree, tabs, splits, fuzzy file finder and project-wide search.
- **Code help.** Errors, completion, go to definition, references and rename, using the
  [language servers](docs/CODE.md) you have installed.
- **Agents.** A side panel for Claude, Codex, Gemini and [others](docs/AGENTS.md). It uses your existing account and
  your MCP servers.
- **Menus and mouse support.** The menus show the shortcut for every command.
- **Vim keys are optional.** Switch them off in the options, and you get the [usual shortcuts](docs/PROJECT.md#without-vims-keys).
- **An off switch.** Click the drop in the toolbar to turn off all the blood effects.

## How fast?

| | **Bled** | Neovim 0.13 in Alacritty | Zed 1.33 |
|---|---|---|---|
| Key press to frame, median | **0.8 ms** | 2.4 ms | 2.9 ms |
| Key press to frame, 99th percentile | **1.7 ms** | 3.1 ms | 3.7 ms |
| Launch to first frame | **81 ms** | 92 ms | 241 ms |
| Memory with one file open | **43 MB** | 89 MB | 292 MB |

Measured on a laptop with a Ryzen 7 6800H, using its integrated graphics. A script sends key presses and records when
the editor hands its next frame to the compositor. All three opened the same file in the same window size, with empty
profiles and no language servers. Run `tools/versus/run.sh` to repeat it on your machine.

A few caveats. Your monitor adds its own delay on top, usually more than any number in this table. Part of Neovim's
time is Alacritty's, so another terminal will give different results. And Zed does a lot more than Bled.

Bled also scrolls at 165 Hz, loads a 100 MB file in 0.2 seconds, and draws no frames while idle.

## Install

On **Linux** and **macOS**:

```sh
curl -fsSL https://raw.githubusercontent.com/Tech-Matt/bled/main/install.sh | sh
```

On **Windows**, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/Tech-Matt/bled/main/install.ps1 | iex
```

Then run `bled .` in a project. It installs into your home folder and doesn't need admin rights. Bled checks for
updates when it starts and every hour while it's open. If there's one, a pop-up offers to install it, and `:update` does
the same. Set `updates` to `"auto"` to install them without asking, or to `"off"` to never check.

| | Status |
|---|---|
| Linux | Developed here, on Wayland. The installer is tested on Arch and Ubuntu 22.04 |
| Windows | Installs, starts and draws in an automated test. Not used for real work yet |
| macOS | Same as Windows, on Apple silicon. Intel Macs aren't supported |

If you try it on Windows or macOS, please open an issue and tell me how it went.

### Build it yourself

You need x86-64 Linux with `clang`, `curl`, `unzip` and the development packages for Wayland, xkbcommon, xcb, HarfBuzz,
Fontconfig and FreeType.

```sh
tools/setup.sh      # installs the right versions of Blood and wgpu-native into your home folder
export PATH="$HOME/.blood/bin:$PATH" BLOOD_CC="$PWD/tools/wgpu-cc"
blood build bled.main -o build/bled --release
build/bled .
```

For Windows and macOS, see [PLATFORMS.md](docs/PLATFORMS.md).

## First steps

Press `Space ?` for a three-minute tour. The keys you'll need most:

| Key | |
|---|---|
| `Space o` | open a folder |
| `Space f` | find a file |
| `Space /` | search in all files |
| `Space e` | file tree |
| `Space a` | agent panel |
| `Space p` | all commands |
| `Space ,` | options |

The docs cover [the new modes](docs/MODES.md), [Vim compatibility](docs/VIM.md) and
[projects and settings](docs/PROJECT.md).

## Licence

Copyright © 2026 Mattia Rizzo (aka Tech-Matt).

Bled is licensed under the [GNU GPL, version 3](LICENSE). The code in `vendor` comes from Blood and keeps
[its own licence](vendor/LICENSE). Release downloads include the licences of all the libraries in them.
