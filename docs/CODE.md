# Code help

Bled shows mistakes while you type, suggests what could come next, and knows where things come from. For most
languages that's the work of a language server, a separate program that you may already have. Bled finds it and
starts it when you open a file.

| Key | Command | |
|---|---|---|
| `K` | | says what this is, and what's wrong with it. Any key closes it |
| `gd` | | goes to where it comes from |
| `gr` | | lists everywhere it's used. Typing narrows the list |
| `Ctrl-O` `Ctrl-I` | | goes back to where you were, and forward again |
| `Space r` | `:rename NAME` | gives it another name in the whole project |
| `]d` `[d` | | next and previous problem in this file |
| `Space d` | `:problems` | all problems of the project, mistakes before warnings |

**Suggestions** open by themselves while you type. Tab takes the first one. With Ctrl-N, Ctrl-P or the arrows
you choose another, and then Enter takes it too. As long as you haven't chosen anything, Enter is just a new
line. Ctrl-Space asks for suggestions anywhere. `.` and macros repeat them like anything else you type.

**Mistakes** have light letters on a dark red block, and what's wrong is written behind the line. Warnings are
underlined in amber. In the line you're typing in, there's only a thin line and no text.

**Renaming** first checks every place in every file. If one of them isn't what it should be, nothing gets
changed. Files that weren't open get a tab, and nothing is saved until you do that with `:wa`.

## Languages

| Language | Program | |
|---|---|---|
| Blood | `blood lsp` | for mistakes. Everything else comes from Bled itself, see below |
| Rust | `rust-analyzer` | asks first |
| C and C++ | `clangd` | |
| Python | `pyright-langserver` | asks first |
| TypeScript and JavaScript | `typescript-language-server` | asks first |
| Go | `gopls` | asks first |
| Zig | `zls` | asks first |

Only Blood and Rust have been tried so far. The others speak the same protocol. If there's no server, you
still get suggestions: the words that are already in your open files.

**Asks first** means that the server runs code from the project as soon as it opens it, like the build scripts
of a Rust crate or the Python inside a project. In a project you just downloaded, that's somebody else's code on your computer. So Bled waits
until you type `:trust`. It remembers the folder in `~/.local/state/bled/trusted`.

Another program for a language goes into the settings:

```toml
[languages.python]
server = "pylsp"
args = []

[languages.go]
server = "off"
```

`code_help = false` turns all of it off, and `suggestions = false` only the list that opens by itself. Both are
in the options too. `:restart` starts the servers again if one gets stuck.

## Blood

`blood lsp` 0.0.23 finds mistakes, but it can't suggest or rename anything, and it rarely finds where something
comes from. So Bled reads all Blood code of the project itself and works out what each name means.

It knows about 98 in 100 names in Bled's own source. When it can't tell what something means, it doesn't guess: a
rename leaves that place alone and says so, and `Space R` lists those places. To check that, 64 names were renamed
in copies of this project. Whenever Bled was sure of every place, the compiler accepted the result.

A Blood project needs a `package.blood` or `workspace.blood`. Without one, `blood lsp` finds nothing.

## What it costs

Servers run next to Bled and never hold up a key. They only hear about a change once its frame is on its way to
the screen. They can be big, though: rust-analyzer took 610 MB for a tiny project, and `blood lsp` 790 MB for
this one.

At most three servers run at the same time. Files over 4 MB get no help.

## Not there yet

- What a function wants while you fill in its arguments, quick fixes, and formatting.
- Explanations under the mouse.
- Suggestions that bring their own `use` line, and templates with gaps to fill in.
- Suggestions with several cursors.
