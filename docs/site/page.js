const still = matchMedia("(prefers-reduced-motion: reduce)").matches
const { sin, cos, sqrt, abs, floor, min, max, exp } = Math
const clamp = (x, a, b) => min(max(x, a), b)
const part = x => x - floor(x)
const smooth = x => { const c = clamp(x, 0, 1); return c * c * (3 - 2 * c) }

// The logo. This is bled/liquid.blood in another language, so change both or they'll drift apart.
const liquid = (() => {
  const canvas = document.getElementById("logo")
  const [W, H, COLS, ROWS, FACES, BULGE] = [330, 150, 165, 75, 96, 9]
  const bytes = Uint8Array.from(atob(FIELD), c => c.charCodeAt(0))
  const view = new DataView(bytes.buffer)
  const baked = Float32Array.from({ length: COLS * ROWS }, (_, i) => view.getInt16(i * 2, true) / 256)
  const pen = canvas.getContext("2d")
  let w = 0, h = 0, field, lift, grain, picture

  // The colour and the amount of ink for each direction the surface can face.
  const light = new Float32Array(FACES * FACES * 4)
  const spot = (r, at, wide) => exp(-r.reduce((sum, v, i) => sum + ((v - at[i]) / wide[i]) ** 2, 0))
  for (let j = 0; j < FACES; j++) for (let i = 0; i < FACES; i++) {
    const nx = (i + 0.5) / FACES * 2 - 1, ny = (j + 0.5) / FACES * 2 - 1
    const nz = sqrt(max(1 - nx * nx - ny * ny, 0))
    const r = [2 * nx * nz, 2 * ny * nz, 2 * nz * nz - 1]
    const sun = max(0, 0.30 * nz - 0.56 * nx - 0.77 * ny), rim = (1 - nz) ** 2, under = max(0, 0.36 * nx + 0.91 * ny)
    const ruby = 0.43 + 0.48 * sun ** 2 + 0.45 * under ** 3 + 0.31 * rim
    const spec = 1.28 * spot(r, [-0.41, -0.78, 0.47], [0.38, 0.109, 0.6]) + 0.42 * spot(r, [-0.46, -0.76, 0.54], [0.68, 0.29, 0.82])
      + 0.91 * spot(r, [-0.88, -0.18, -0.17], [0.095, 0.31, 0.7]) + 0.64 * spot(r, [0.62, 0.63, -0.44], [0.31, 0.11, 0.65]) + rim * sun * 1.4
    const t = smooth((spec - 0.07) / 0.93), red = 0.65 + 0.35 * ruby
    light.set([247 * red * (1 - t) + 247 * t, 9.4 * red * (1 - t) + 242 * t, 29 * red * (1 - t) + 232 * t, 0.1 + 0.87 * ruby + 0.42 * spec], (j * FACES + i) * 4)
  }

  function size() {
    // Two screen points per grain, which is about what the editor uses.
    const nw = clamp(floor(canvas.clientWidth / 1.6), 120, 480), nh = floor(nw * H / W)
    if (nw === w) return
    w = canvas.width = nw; h = canvas.height = nh
    field = new Float32Array(w * h); lift = new Float32Array(w); picture = pen.createImageData(w, h)
    grain = Float32Array.from({ length: w * h }, (_, i) => part(52.9829189 * part(0.06711056 * (i % w) + 0.00583715 * floor(i / w))))
  }

  function height(x, y) {
    const u = x * 0.5 - 0.25, v = y * 0.5 - 0.25
    if (u < 0 || v < 0) return -20
    const i = u | 0, j = v | 0
    if (i + 1 >= COLS || j + 1 >= ROWS) return -20
    const at = j * COLS + i, fu = u - i
    const top = baked[at] + (baked[at + 1] - baked[at]) * fu
    return top + (baked[at + COLS] + (baked[at + COLS + 1] - baked[at + COLS]) * fu - top) * (v - j)
  }

  function melt(dx0, dy0, r, scale) {
    const soft = 3.5, reach = r + 8
    const x0 = floor(max(dx0 - reach, 0) / scale), x1 = min(floor(max(dx0 + reach, 0) / scale), w)
    const y0 = floor(max(dy0 - reach, 0) / scale), y1 = min(floor(max(dy0 + reach, 0) / scale), h)
    for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) {
      const dx = x * scale - dx0, dy = y * scale - dy0, far = dx * dx + dy * dy
      const b = far < r * r ? (r * r - far) / (2 * BULGE) : r - sqrt(far)
      const a = field[y * w + x], f = clamp(0.5 + 0.5 * (a - b) / soft, 0, 1)
      field[y * w + x] = b * (1 - f) + a * f + soft * f * (1 - f)
    }
  }

  function paint(time) {
    const scale = W / w, slope = BULGE / scale * 0.5, half = FACES / 2
    const p = part(time / 1.25), beat = exp(-(((p - 0.08) / 0.055) ** 2)) + 0.55 * exp(-(((p - 0.30) / 0.065) ** 2))
    const low = 13 * (1 - smooth((time - 3.1) / 1.5)) - 0.55 * beat
    for (let x = 0; x < w; x++) lift[x] = 1.6 * sin(x * scale * 0.055 - time * 1.1) + sin(x * scale * 0.14 + time * 1.7)
    for (let y = 0; y < h; y++) {
      const v = y * scale, push = 1.5 * sin(v * 0.09 + time * 1.3) + 0.9 * sin(v * 0.21 + time * 2.1)
      for (let x = 0; x < w; x++) field[y * w + x] = height(x * scale + push, v + lift[x]) - low
    }
    for (let k = 0; k < 7; k++) {
      const turn = k * 2.4 + time * (0.13 + 0.05 * sin(k * 7.9)) * (k % 2 ? -1 : 1)
      melt(W * (0.5 + (0.44 + 0.05 * sin(k * 4 + time * 0.31)) * sin(turn)),
        H * (0.5 + (0.36 + 0.05 * sin(k * 1.3 + time * 0.43)) * cos(turn)), 3.6 + 5.2 * abs(sin(k * 5.1 + 1)), scale)
    }
    const out = picture.data
    out.fill(0)
    for (let y = 1; y < h - 1; y++) for (let x = 1; x < w - 1; x++) {
      const i = y * w + x, f = field[i]
      if (f <= 0) continue
      const gx = (max(field[i - 1], 0) - max(field[i + 1], 0)) * slope, gy = (max(field[i - w], 0) - max(field[i + w], 0)) * slope
      const up = sqrt(f * 2 * BULGE) * 0.75 + 0.3, one = 1 / sqrt(gx * gx + gy * gy + up * up)
      const at = (((gy * one + 1) * half | 0) * FACES + ((gx * one + 1) * half | 0)) * 4
      if (light[at + 3] <= grain[i]) continue
      out[i * 4] = light[at]; out[i * 4 + 1] = light[at + 1]; out[i * 4 + 2] = light[at + 2]; out[i * 4 + 3] = 255
    }
    pen.putImageData(picture, 0, 0)
  }

  // It only runs while somebody can see it, and goes on where it was after a pause.
  let time = 3.1, last = 0, seen = true
  function frame(now) {
    if (!seen) { last = 0; return }
    requestAnimationFrame(frame)
    if (last && now - last < 30) return
    time += last ? min(now - last, 50) / 1000 : 0
    last = now
    paint(time)
  }
  size()
  addEventListener("resize", () => { size(); paint(still ? 60 : time) })
  if (still) return paint(60)
  new IntersectionObserver(([e]) => {
    const was = seen
    seen = e.isIntersecting
    if (seen && !was) requestAnimationFrame(frame)
  }).observe(canvas)
  requestAnimationFrame(frame)
})()

// Tears the top and the bottom of a block of ink, like in the editor.
function tear(el, seed) {
  const w = el.offsetWidth, h = el.offsetHeight, D = 1.5
  const chance = (k, n) => part(sin(k * 12.9898 + n * 78.233) * 437.585)
  const side = (k, edge, inward) => {
    const out = []
    for (let x = 0, n = 0; x < w; n++) {
      const to = min(x + (3 + floor(chance(k, n) * 9)) * D, w), kind = chance(k + 5, n + 0.5)
      const y = edge + inward * (kind < 0.14 ? 2 : kind < 0.62 ? 1 : 0) * D
      out.push([x, y], [to, y])
      x = to
    }
    return out
  }
  const points = [...side(seed, 0, 1), ...side(seed + 31, h, -1).reverse()]
  el.style.clipPath = `polygon(${points.map(([x, y]) => `${x}px ${y}px`).join()})`
}
const tearAll = () => document.querySelectorAll(".ink, .state").forEach((el, i) => tear(el, i * 7 + 3))
tearAll()
document.fonts?.ready.then(tearAll)
addEventListener("resize", tearAll)

// Shows the command for the system you're on. Without JavaScript both are there.
const tabs = [...document.querySelectorAll("[role=tab]")]
function show(tab) {
  for (const t of tabs) {
    const on = t === tab
    t.setAttribute("aria-selected", on)
    t.tabIndex = on ? 0 : -1
    document.getElementById(t.getAttribute("aria-controls")).hidden = !on
  }
}
tabs.forEach((t, i) => {
  t.onclick = () => show(t)
  t.onkeydown = e => {
    if (e.key !== "ArrowLeft" && e.key !== "ArrowRight") return
    const next = tabs[(i + 1) % tabs.length]
    show(next); next.focus()
  }
})
document.querySelector(".tabs").hidden = false
show(tabs[/Windows/.test(navigator.userAgent) ? 1 : 0])

for (const b of document.querySelectorAll(".cmd button")) {
  b.hidden = false
  b.onclick = async () => {
    const code = b.previousElementSibling
    try { await navigator.clipboard.writeText(code.textContent); b.textContent = "copied" }
    catch { getSelection().selectAllChildren(code); b.textContent = "Ctrl-C" }
    setTimeout(() => { b.textContent = "copy" }, 1600)
  }
}

// The films play while they're on the screen. If you asked your system for less motion, you start them yourself.
const films = document.querySelectorAll("video")
if (!still) {
  const watch = new IntersectionObserver(all => all.forEach(e => {
    if (e.isIntersecting) e.target.play().catch(() => { e.target.controls = true })
    else e.target.pause()
  }), { threshold: 0.35 })
  films.forEach(v => {
    v.controls = false
    watch.observe(v)
    v.onclick = () => { v.controls = true }
  })
}

// The bar at the bottom knows where you are, and j and k work because of course they do.
const parts = [...document.querySelectorAll("[data-name]")], where = document.getElementById("where"), far = document.getElementById("far")
function follow() {
  const all = document.documentElement.scrollHeight - innerHeight, end = scrollY >= all - 2
  const now = end ? parts.at(-1) : parts.findLast(p => p.getBoundingClientRect().top < innerHeight * 0.4) ?? parts[0]
  where.textContent = now.dataset.name
  far.textContent = scrollY < 2 ? "Top" : end ? "Bot" : `${Math.round(scrollY / all * 100)}%`
  document.querySelectorAll("nav a").forEach(a => a.classList.toggle("on", a.hash === `#${now.id}`))
}
addEventListener("scroll", follow, { passive: true })
addEventListener("resize", follow)
follow()

let before = ""
addEventListener("keydown", e => {
  if (e.ctrlKey || e.altKey || e.metaKey || e.target.closest("video, input, textarea")) return
  const go = { j: 90, k: -90, d: innerHeight / 2, u: -innerHeight / 2 }[e.key]
  if (go) scrollBy({ top: go, behavior: "instant" })
  else if (e.key === "G") scrollTo({ top: document.documentElement.scrollHeight })
  else if (e.key === "g" && before === "g") { scrollTo({ top: 0 }); before = ""; return }
  before = e.key
})
