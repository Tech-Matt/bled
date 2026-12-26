# Code help

Bled shows errors as you type, completes code, and jumps to definitions and references. For most languages it uses a
language server. If you have one installed, Bled starts it when you open a file.

| Key | Command | |
|---|---|---|
| `K` | | shows documentation and errors for what's under the cursor. Any key closes it |
| `gd` | | goes to the definition |
| `gr` | | lists all references. Type to filter |
| `Ctrl-O` `Ctrl-I` | | goes back to where you were, and forward again |
| `Space r` | `:rename NAME` | renames it in the whole project |
| `]d` `[d` | | next and previous problem in this file |
| `Space d` | `:problems` | all problems in the project, errors first |

**Suggestions** appear while you type. Tab accepts the first one. You can pick another with Ctrl-N, Ctrl-P or the
arrows, and then Enter accepts it too. If you haven't picked one, Enter starts a new line. Ctrl-Space shows suggestions
at any time. `.` and macros repeat accepted suggestions like typed text.

**Errors** are shown as light text on dark red, with the message at the end of the line. Warnings have an amber
underline. The line you're typing in only gets a thin underline and no message.

**Renaming** checks all files before it changes anything. If one of them changed in the meantime, the rename is
cancelled. Affected files open in tabs, and nothing is saved until you type `:wa`.

## Languages

| Language | Program | |
|---|---|---|
| Blood | `blood lsp` | only for errors. Bled does the rest itself, see below |
| Rust | `rust-analyzer` | asks first |
| C and C++ | `clangd` | |
| Python | `pyright-langserver` | asks first |
| TypeScript and JavaScript | `typescript-language-server` | asks first |
| Go | `gopls` | asks first |
| Zig | `zls` | asks first |

Only Blood and Rust have been properly tested so far. The others use the same protocol and should work. Without a
server you still get suggestions, taken from the words in your open files.

**Asks first** means the server runs code from the project when it starts, for example the build scripts of a Rust
crate. That's a risk in a project you just downloaded, so Bled waits until you type `:trust`. Trusted folders are
remembered in `~/.local/state/bled/trusted`.

To use a different server for a language, or none:

```toml
[languages.python]
server = "pylsp"
args = []

[languages.go]
server = "off"
```

`code_help = false` turns off everything on this page. `suggestions = false` only stops suggestions from appearing
while you type. Both are in the options too. If a server gets stuck, `:restart` restarts them all.

## Blood

`blood lsp` 0.0.23 reports errors, but it has no completion or rename and rarely finds a definition. So Bled has its
own index of the Blood code in your project.

In Bled's own source, it can resolve about 98 out of 100 names. If it isn't sure about one, a rename leaves it alone
and tells you, and `Space R` lists those places. To test this, 64 names were renamed in copies of this project. In
every case where Bled was sure about all the places, the result still compiled.

A Blood project needs a `package.blood` or `workspace.blood`. Without one, `blood lsp` finds nothing.

## What it costs

Servers run in the background and don't slow down typing. Bled draws each change first and tells the server
afterwards. They can use a lot of memory, though: rust-analyzer took 610 MB for a tiny project, and `blood lsp` took
790 MB for this one.

At most three servers run at the same time. Files over 4 MB get no help.

## Not there yet

- Signature help, quick fixes and formatting.
- Documentation on mouse hover.
- Automatic imports and snippets.
- Suggestions with several cursors.
