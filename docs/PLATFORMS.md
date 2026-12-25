# Linux, macOS and Windows

It's one program with one set of sources. What differs between the systems is in `bled/home.blood`, and the
windows, fonts and graphics come from Blood's `ui`.

| | Linux | Windows | macOS |
|---|---|---|---|
| Graphics | Vulkan, through wgpu | Direct3D 12 | Metal |
| Settings | `~/.config/bled/config.toml` | `%APPDATA%\Bled\config.toml` | `~/.config/bled/config.toml` |
| Unsaved changes | `~/.local/state/bled` | `%LOCALAPPDATA%\Bled\state` | `~/Library/Application Support/Bled` |
| Checked so far | every day, on a real screen | in Wine: typing, saving, a crash and getting the text back | our own code compiles. It has never run |

`XDG_CONFIG_HOME` and `XDG_STATE_HOME` count on all three.

On a Mac, Command does what it does everywhere (C, X, V, Z, S, F, A, W, Q), and Ctrl stays with Vim.

## Building

**Linux:** `tools/setup.sh` gets what's needed and says how to go on.

**Windows, from Linux:** needs `zig` and `clang`, and nothing from Microsoft.

    BLOOD_CC="$PWD/tools/win-cc" blood build bled.main --target windows-x64 -o build/bled.exe --release

**macOS:** on a Mac with Xcode's command line tools, `blood build bled.main -o build/bled --release`. The
workflow in `.github/workflows/mac.yml` does that on GitHub and runs the tests, but only if you start it.
