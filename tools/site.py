#!/usr/bin/env python3
"""Fills in the parts of the web page that come from somewhere else in the project.

usage: tools/site.py            writes them
       tools/site.py --check    writes nothing, and fails if the page is out of date

The page is docs/index.html. Its milestones come from ROADMAP.md, so there's only one list to keep up to
date, and the shape of the logo comes from bled/logo.blood. Run it after changing either of them.
"""
import array, base64, html, re, sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
STATES = {"done": "done", "in progress": "next", None: "later"}
OPEN, CLOSE = "<!-- from ROADMAP.md -->", "<!-- end of ROADMAP.md -->"


def inline(s):
    s = html.escape(s, quote=False)
    s = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", s)
    s = re.sub(r"`(.+?)`", r"<code>\1</code>", s)
    return re.sub(r"\[(.+?)\]\((.+?)\)", r'<a href="\2">\1</a>', s)


def item(s):
    """One line of a list, which can have a box to tick in front of it."""
    if s.startswith("[x] "):
        return f'<li class="ok"><span class="hide">Done: </span>{inline(s[4:])}</li>'
    if s.startswith("[ ] "):
        return f'<li class="open">{inline(s[4:])}</li>'
    return f"<li>{inline(s)}</li>"


def blocks(text):
    """Paragraphs, lists and the headings inside a milestone, which is all the roadmap uses."""
    out = []
    for part in text.strip().split("\n\n"):
        if part.startswith("### "):
            out.append(f"<h4>{inline(part[4:].strip())}</h4>")
        elif part.startswith("- "):
            items = [" ".join(i.split()) for i in re.split(r"^- ", part, flags=re.M)[1:]]
            out.append("<ul>" + "".join(map(item, items)) + "</ul>")
        else:
            out.append(f"<p>{inline(' '.join(part.split()))}</p>")
    return "\n".join(out)


def roadmap(text):
    intro, *parts = re.split(r"^## ", text, flags=re.M)
    steps, rest = [], []
    for part in parts:
        head, body = part.split("\n", 1)
        m = re.fullmatch(r"(\d+\.\d+): (.+?)(?: \((done|in progress)\))?", head.strip())
        if not m:
            rest.append(f'<div class="run"><h3>{inline(head)}</h3>\n{blocks(body)}</div>')
            continue
        version, name, state = m.groups()
        tag = f' <span class="state">{state}</span>' if state else ""
        # Folded, a milestone still says what it's about. Only the one in progress starts open.
        about, *parts_of_it = re.split(r"^(?=### )", body, maxsplit=1, flags=re.M)
        fold = " open" if state == "in progress" else ""
        steps.append(f'<li class="{STATES[state]}"><details{fold}><summary><h3><b>{version}</b> {inline(name)}{tag}</h3>\n'
                     f'<span class="about">{inline(" ".join(about.split()))}</span></summary>\n{blocks("".join(parts_of_it))}</details></li>')
    if not steps:
        sys.exit("site: found no milestones in ROADMAP.md")
    first = blocks(intro.split("\n", 1)[1])
    return first + '\n<ol class="steps">\n' + "\n".join(steps) + "\n</ol>\n" + "\n".join(rest)


def logo(source):
    numbers = source.split("FIELD: [i16; ", 1)[1].split("= [", 1)[1].split("]", 1)[0]
    field = array.array("h", [int(n) for n in re.findall(r"-?\d+", numbers)])
    assert len(field) == 165 * 75
    if sys.byteorder == "big":
        field.byteswap()
    return ("// The shape of the logo, from bled/logo.blood. tools/site.py writes this file.\n"
            f'const FIELD = "{base64.b64encode(field.tobytes()).decode()}"\n')


page = root / "docs/index.html"
old = page.read_text()
before, rest = old.split(OPEN)
after = rest.split(CLOSE)[1]
new = {
    page: before + OPEN + "\n" + roadmap((root / "ROADMAP.md").read_text()) + "\n" + CLOSE + after,
    root / "docs/site/field.js": logo((root / "bled/logo.blood").read_text()),
}
stale = [p for p, text in new.items() if not p.exists() or p.read_text() != text]
if "--check" in sys.argv:
    if stale:
        sys.exit("site: out of date, run tools/site.py: " + ", ".join(p.name for p in stale))
else:
    for p in stale:
        p.write_text(new[p])
        print("wrote", p.relative_to(root))
