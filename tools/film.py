#!/usr/bin/env python3
"""Turns a script of key presses into a GIF of Bled, with the keys shown in the corner.

    tools/film.py BLED OUT.gif FILE KEYS [WIDTH [X,Y,W,H]]

FILE can be a folder, for the start screen. With X,Y,W,H you only get that part, without the keys.

Bled draws every picture itself (see `film` in bled/bench.blood). This only adds the keys and packs it all up.
It uses the settings of an empty home folder, so nobody's own setup ends up in the README.
"""
import os
import pathlib
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw, ImageFont

NAMES = {9: "Tab", 10: "Enter", 13: "Enter", 27: "Esc", 32: "Space", 127: "Backspace"}
# How many pictures a key stays, and how many keys fit: enough to read `d2w` as one thing.
STAY, MOST = 34, 9


def font(size):
    path = subprocess.run(["fc-match", "-f", "%{file}", "FiraCode Nerd Font Mono:bold"], capture_output=True, text=True, check=True).stdout
    return ImageFont.truetype(path, size)


def name(k):
    if k in NAMES:
        return NAMES[k]
    return "Ctrl-" + chr(k + 96) if k < 27 else chr(k)


def caption(picture, words, face):
    """Draws the last keys as one label, bottom right and clear of the status bar."""
    draw = ImageDraw.Draw(picture)
    w, h = picture.size
    x = w - 40
    for i, word in enumerate(reversed(words)):
        wide = max(int(draw.textlength(word, font=face)) + 32, 60)
        box = (x - wide, h - 152, x, h - 84)
        draw.rounded_rectangle(box, 14, fill="#f4ddd6" if i == 0 else "#5a0d17", outline="#140306", width=4)
        draw.text(((box[0] + box[2]) / 2, (box[1] + box[3]) / 2 - 2), word, font=face, anchor="mm", fill="#140306" if i == 0 else "#ffc9b8")
        x -= wide + 8


def main():
    bled, out, file, keys = sys.argv[1:5]
    wide = int(sys.argv[5]) if len(sys.argv) > 5 else 880
    part = sys.argv[6].replace(",", ":").split(":") if len(sys.argv) > 6 else None
    crop = "crop={2}:{3}:{0}:{1},".format(*part) if part else ""
    with tempfile.TemporaryDirectory() as tmp:
        home = os.path.join(tmp, "home")
        os.makedirs(home)
        env = dict(os.environ, HOME=home, XDG_CONFIG_HOME=home, XDG_STATE_HOME=home, XDG_DATA_HOME=home)
        # Without this it starts by asking whether it may run a language server.
        os.makedirs(os.path.join(home, "bled"))
        with open(os.path.join(home, "bled", "config.toml"), "w") as f:
            f.write("code_help = false\n")
        file = os.path.abspath(file)
        folder, file = (file, "") if os.path.isdir(file) else os.path.split(file)
        subprocess.run([os.path.abspath(bled), "--film", tmp, file, keys], cwd=folder, env=env, check=True)
        pictures = sorted(pathlib.Path(tmp).glob("[0-9]*.png"))
        pressed = [tuple(map(int, line.split())) for line in open(os.path.join(tmp, "keys.txt"))]
        face = font(34)
        raw = subprocess.Popen(
            ["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % Image.open(pictures[0]).size, "-r", "25", "-i", "-",
             "-vf", f"{crop}scale={wide}:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=160:stats_mode=full[p];[b][p]paletteuse=dither=none:diff_mode=rectangle", "-loop", "0", out],
            stdin=subprocess.PIPE)
        for n, path in enumerate(pictures):
            picture = Image.open(path).convert("RGB")
            # A pause ends a word: what's left of it goes all at once and not letter by letter.
            words, last = [], None
            for at, k in pressed:
                if at > n:
                    break
                if last is not None and at - last > 14:
                    words = []
                words.append(name(k))
                last = at
            if not part and last is not None and n - last < STAY:
                caption(picture, words[-MOST:], face)
            raw.stdin.write(picture.tobytes())
        raw.stdin.close()
        if raw.wait():
            sys.exit("ffmpeg didn't like that")
    print(f"{out}: {len(pictures)} pictures, {os.path.getsize(out) // 1024} KB")


main()
