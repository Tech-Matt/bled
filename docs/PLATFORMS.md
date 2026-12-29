# Linux, macOS and Windows

All three systems share the same source code. The few differences are in `bled/home.blood`. Windows, fonts and graphics
are handled by Blood's `ui` package.

| | Linux | Windows | macOS |
|---|---|---|---|
| Graphics | Vulkan, through wgpu | Direct3D 12 | Metal |
| Settings | `~/.config/bled/config.toml` | `%APPDATA%\Bled\config.toml` | `~/.config/bled/config.toml` |
| Unsaved changes | `~/.local/state/bled` | `%LOCALAPPDATA%\Bled\state` | `~/Library/Application Support/Bled` |
| Tested so far | everything, on a real desktop | typing, saving and crash recovery in Wine. Installing, starting and drawing on a GitHub Windows runner | building, installing and drawing on a GitHub Mac runner. Typing is untested |

`XDG_CONFIG_HOME` and `XDG_STATE_HOME` are respected on all three.

On a Mac, the usual Command shortcuts work (C, X, V, Z, S, F, A, W, Q), and Ctrl is used for Vim commands.

## Installing and updating

`install.sh` and `install.ps1` download the latest release from GitHub, verify its checksum, and make sure it starts
before replacing the old version. Everything goes into your home folder, so no admin rights are needed.

| | Linux | Windows | macOS |
|---|---|---|---|
| Bled | `~/.local/share/bled/app` | `%LOCALAPPDATA%\Programs\Bled` | `~/Applications/Bled.app` |
| The command | `~/.local/bin/bled` | on your PATH | `~/.local/bin/bled` |
| Uninstall | `sh install.sh --remove` | `install.ps1 -Remove` | `sh install.sh --remove` |
| Needs | x86-64 from about 2013, glibc 2.28, a Vulkan driver | Windows 10 | macOS 15 and an Apple chip. Blood 0.0.23 can't build it for Intel |

Bled checks GitHub for a new version when it starts and every hour while it's open. Windows that open within ten minutes
of each other share one check. If there's a new version, a pop-up offers to install it. That happens in the background,
and you get it the next time you start Bled. "Not now" hides the pop-up for a day. `:update` works too. Set
`updates = "auto"` to install updates automatically, or `"off"` to never check. If you built Bled yourself, it doesn't
check for updates.

## Making a release

`tools/release.sh` builds and packages a release. `tools/test-install.sh` installs it into an empty home folder,
updates it, and checks that a damaged download doesn't break anything. The workflow in `.github/workflows/release.yml`
does this for all three systems, since a Mac build needs a Mac. You have to start it by hand, and it creates a draft
release at most. It never publishes anything.

## Building

**Linux:** run `tools/setup.sh` and follow what it prints. The result is meant for your own computer. To build one that
also runs on older distributions, install `zig` and set `BLOOD_CC="$PWD/tools/linux-cc"`.

**Windows, from Linux:** you need `zig` and `clang`, but no Microsoft SDK.

    BLOOD_CC="$PWD/tools/win-cc" blood build bled.main --target windows-x64 -o build/bled.exe --release

**macOS:** on a Mac with Xcode's command line tools, `blood build bled.main -o build/bled --release`.
