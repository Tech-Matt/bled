# Our patches on top of upstream

`vendor/` is `anomalyco/blood` at the commit in `UPSTREAM`, copied by `tools/vendor.sh`, plus these
changes. After an upgrade, put back the ones upstream still doesn't have and run the `ui` tests.

| Patch | Files | Why | Upstream |
|---|---|---|---|
| Fractional scaling | `ui/linux/wayland_linux.c`, `shell_linux.[ch]`, `protocols_linux.c`, `third_party/` | At 1.5x the window was drawn at 2x and shrunk, so text was soft | #175, patch by djfbryant |
| Timers sleep | `ui/window/run.blood` | One pending timer redrew an idle window at full rate | #2727, patch in the issue |
| Mouse buttons | `ui/linux/`, `ui/field/host.blood`, `ui/ui_host_abi.h` | Right and middle clicks never arrived | merged after v0.0.23, commit `5e1ab940b1` |
| Real refresh rate | `ui/linux/wayland_linux.c`, `shell_linux.[ch]` | Ticks assumed 120 Hz | #3158, ours |
| Bigger input queue | `ui/linux/shell_linux.h`, two tests that assumed 256 | Typed letters were lost while the app was busy | #2859, ours |
| Bigger, faster shape cache | `ui/linux/text_linux.c` | 512 text runs is less than one screen of code, and each lookup searched the font table twice | ours |
| Cheaper text runs | `ui/gpu/paint_text.blood`, `encode.blood` | Hundreds of runs per frame each paid for three `pow` calls and a search | ours |
| Fetch the next frame early | `ui/linux/wgpu_linux.c`, `wayland_linux.c`, `ui_linux.h`, test stubs | It cost up to 0.2 ms between a key press and its frame | ours |
| Light naps while typing | `ui/linux/shell_linux.[ch]`, one test that replaces `poll()` | Between two keys the CPU went into its deepest sleep and dropped its caches, which doubled the time from a key to its frame. Only keys, text and scrolling count, so an animation doesn't keep it awake | ours |
| Skip an idle NVIDIA card | `ui/linux/wgpu_linux.c` | Loading its driver took 40 ms of launch on laptops that draw with the other GPU. `BLED_ALL_GPUS=1` turns this off | ours |
| Crisp enlarged images | `ui/linux/wgpu_linux.c` | The start screen is a small picture drawn larger, and its grains have to stay square | ours |
| Vulkan only | `ui/linux/wgpu_linux.c` | wgpu started OpenGL too, which slowed down launch | ours |

We tried the text weight formula from #3937 and dropped it. It made light text 10% heavier than dark
text, which upstream's `quick_wins` test forbids, and at 2x you could hardly see it.

17 `ui` tests fail in this copy, and all of them failed before our patches too. Most read upstream
files we don't vendor, such as the Windows ones. They're `window_host` (6), `rounded_clip` (2),
`field_offsets` (2), one each in `engine_layout`, `frame_buffers_phase1`, `input_handler`,
`round21_field` and `round21_metal`, plus the `ShellCore.close_host` and `Window.set_theme` tests.
Anything beyond those is ours.
