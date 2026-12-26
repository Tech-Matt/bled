"""Reads what run.sh recorded and prints one line for each editor."""
import bisect
import glob
import re
import statistics
import sys

DAY = 86_400_000_000
LINE = re.compile(r"\[(\d+):(\d\d):(\d\d)\.(\d+)\]\s*(?:\{.*?\}\s*)?(?:-> )?\s*(\w+)[#@]\d+\.(\w+)\((.*)")


def numbers(path):
    return [int(x) for x in open(path).read().split()]


def events(path):
    """When there was a new picture, and when the letter arrived."""
    frames, pending, pressed = [], False, []
    for line in open(path, errors="replace"):
        m = LINE.match(line)
        if not m:
            continue
        h, mi, s, us, what, name, rest = m.groups()
        t = (int(h) * 3600 + int(mi) * 60 + int(s)) * 1_000_000 + int(us)
        if what == "wl_surface" and name == "attach":
            pending = "nil" not in rest
        elif what == "wl_surface" and name == "commit" and pending:
            frames.append(t)
            pending = False
        # Alacritty listens to the keyboard twice, and then every key is in there twice.
        elif what == "wl_keyboard" and name == "key" and re.search(r", 30, 1\)", rest) and (not pressed or t - pressed[-1] > 5000):
            pressed.append(t)
    return frames, pressed


out = sys.argv[1]
for who in sys.argv[2:]:
    waits, starts, idle_frames, cpu, memory, lost = [], [], [], [], [], 0
    for log in sorted(glob.glob(f"{out}/{who}-[0-9].log")):
        base = log[:-4]
        frames, pressed = events(log)
        starts.append((frames[0] - numbers(base + ".start")[0] % DAY) / 1000)
        a, b, busy, mb = numbers(base + ".idle")
        idle_frames.append(sum(a % DAY <= f <= b % DAY for f in frames))
        cpu.append(busy)
        memory.append(mb)
        sent = [k % DAY for k in numbers(base + ".keys")]
        for i, k in enumerate(sent):
            j = bisect.bisect_left(pressed, k)
            if j == len(pressed) or (i + 1 < len(sent) and pressed[j] > sent[i + 1]):
                lost += 1
                continue
            f = bisect.bisect_right(frames, pressed[j])
            if f == len(frames):
                lost += 1
                continue
            # The first few keys find everything cold.
            if i >= 5:
                waits.append((frames[f] - k) / 1000)
    waits.sort()
    at = lambda p: waits[min(len(waits) - 1, int(len(waits) * p))] if waits else float("nan")
    print(f"{who:5} first picture {statistics.median(starts):4.0f} ms {[round(s) for s in starts]} | key to frame p50 {at(.5):5.2f} p95 {at(.95):5.2f} p99 {at(.99):5.2f} ms, n={len(waits)}, lost {lost}"
          f" | {statistics.median(memory):4.0f} MB {memory} | idle in 5 s: {idle_frames} frames, {cpu} ms/s of a core")
