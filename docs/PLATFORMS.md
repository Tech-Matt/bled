# Linux, macOS and Windows

It's one program with one set of sources. What differs between the systems is in `bled/home.blood`, and the
windows, fonts and graphics come from Blood's `ui`.

| | Linux | Windows | macOS |
|---|---|---|---|
| Graphics | Vulkan, through wgpu | Direct3D 12 | Metal |
| Settings | `~/.config/bled/config.toml` | `%APPDATA%\Bled\config.toml` | `~/.config/bled/config.toml` |
| Unsaved changes | `~/.local/state/bled` | `%LOCALAPPDATA%\Bled\state` | `~/Library/Application Support/Bled` |
| Checked so far | on a real screen, with everything | in Wine: typing, saving, a crash and getting the text back. On one of GitHub's Windows machines: installing, starting and drawing | it builds, installs and draws a picture on one of GitHub's Macs. Nobody has typed in it yet |

`XDG_CONFIG_HOME` and `XDG_STATE_HOME` count on all three.

On a Mac, Command does what it does everywhere (C, X, V, Z, S, F, A, W, Q), and Ctrl stays with Vim.

## Installing and updating

`install.sh` and `install.ps1` take the newest release from GitHub, check it against the sum that came with it, and
try whether it starts before the old version goes. Everything lands in your home folder, without a password.

| | Linux | Windows | macOS |
|---|---|---|---|
| Bled | `~/.local/share/bled/app` | `%LOCALAPPDATA%\Programs\Bled` | `~/Applications/Bled.app` |
| The command | `~/.local/bin/bled` | on your PATH | `~/.local/bin/bled` |
| Taking it away | `sh install.sh --remove` | `install.ps1 -Remove` | `sh install.sh --remove` |
| Needs | x86-64 from about 2013, glibc 2.28, a Vulkan driver | Windows 10 | macOS 15 and an Apple chip. Blood 0.0.23 can't build it for Intel |

Once a day Bled asks GitHub for the newest version, and tells you if there is one. `:update` puts it in place while
you go on working, and the next start uses it. With `updates = "auto"` in the settings it does that by itself, and
with `"off"` it never asks. A Bled you built yourself doesn't ask either.

## Making a release

`tools/release.sh` builds and packs, and `tools/test-install.sh` installs the result into an empty home folder, breaks
it in a few ways and updates it. The workflow in `.github/workflows/release.yml` does the same on GitHub for all three
systems, because a Mac build needs a Mac. It only runs if somebody starts it, and it never publishes: at most it makes
a draft.

## Building

**Linux:** `tools/setup.sh` gets what's needed and says how to go on. That build is for your own computer. With
`BLOOD_CC="$PWD/tools/linux-cc"` and `zig` it also runs on older systems.

**Windows, from Linux:** needs `zig` and `clang`, and nothing from Microsoft.

    BLOOD_CC="$PWD/tools/win-cc" blood build bled.main --target windows-x64 -o build/bled.exe --release

**macOS:** on a Mac with Xcode's command line tools, `blood build bled.main -o build/bled --release`.
