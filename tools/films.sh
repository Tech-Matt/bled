#!/bin/bash
# Films the GIFs in the README again, all of them at once. Needs ffmpeg, git and Python with Pillow.
#
#     blood build bled.main -o build/bled --release && tools/films.sh
#
# In the scripts, ¤ waits half a second and ¦ switches between typing at an easy pace and at a quick one.
set -euo pipefail
cd "$(dirname "$0")/.."
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
mkdir -p "$d/heart/src" docs/media
cat > "$d/heart/src/heart.rs" <<'R'
use std::{thread, time::Duration};

/// Beats until somebody stops it.
pub struct Heart {
    rate: u32,
    beats: u64,
}

impl Heart {
    pub fn new(rate: u32) -> Self {
        Heart { rate, beats: 0 }
    }

    pub fn beat(&mut self, blood: &mut Vec<f32>) {
        for drop in blood.iter_mut() {
            *drop *= 0.98;
        }
        if self.beats % 100 == 0 {
            println!("still here, {} beats", self.beats);
        }
        self.beats += 1;
        thread::sleep(Duration::from_millis(60_000 / self.rate as u64));
    }
}
R
printf 'mod heart;\n\nfn main() {\n    let mut blood = vec![5.0; 1_000];\n    heart::Heart::new(72).beat(&mut blood);\n}\n' > "$d/heart/src/main.rs"
printf '# heart\n\nA small program that beats.\n' > "$d/heart/README.md"
# The git marks need a commit to compare with.
git -C "$d/heart" init -q
git -C "$d/heart" add -A
git -C "$d/heart" -c user.name=heart -c user.email=heart@example.com commit -qm start

film() { tools/film.py build/bled "docs/media/$1.gif" "$d/heart/$2" "$3" 1320 2>&1 | grep -v '^window'; }
film hero '' $'¤¤¤¤¤¤¤ f¤hea¤\r¤6Gw h¤na¤cw¦pulses¦\x1b\x1b¤19Gci¤¤¤"¤¦ba-dum¦\x1b¤¤¤' &
film aim src/heart.rs $'¤14Gwwwd¤¤¤¤}¤¤u¤¤19Gci¤¤¤¤"¤ba-dum\x1b¤¤¤' &
film hunt src/heart.rs $'¤6Gw¤ h¤¤n¤n¤n¤x¤a¤¤cw¤pulses¤\x1b¤\x1b¤¤¤' &
film vein src/heart.rs $'¤16Gw¤ v¤¤k¤¤k¤¤j¤¤l¤¤l¤¤d¤¤u¤¤' &
film fresh src/heart.rs $'¤16Gwwww¤ct;0.5\x1b¤¤jjjO// ba-dum\x1b¤¤¤¤¤¤¤¤¤¤¤¤[c¤ g¤¤¤¤ u¤¤¤¤' &
wait
