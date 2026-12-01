type Cell = [number, number, string]
type P = [number, number]

const S = 16
const T = 14
const GLYPHS = ['$', '%', 'X', ':', 't', 'S', ';', '*']
const GRASS = ["'", ';', ':', 'v', '"', ',']

let seed = 11
const rand = () => {
  seed = (seed * 16807) % 2147483647
  return seed / 2147483647
}

const inPoly = (x: number, y: number, pts: P[]) => {
  let inside = false
  for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) {
    const [xi, yi] = pts[i]!
    const [xj, yj] = pts[j]!
    if (yi > y !== yj > y && x < ((xj - xi) * (y - yi)) / (yj - yi) + xi) {
      inside = !inside
    }
  }
  return inside
}

const edge = (x: number, y: number, pts: P[]) => {
  let best = Infinity
  for (let i = 0; i < pts.length; i++) {
    const [ax, ay] = pts[i]!
    const [bx, by] = pts[(i + 1) % pts.length]!
    const dx = bx - ax
    const dy = by - ay
    const t = Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy)))
    best = Math.min(best, Math.hypot(x - ax - t * dx, y - ay - t * dy))
  }
  return best
}

const line = (a: P, b: P) => {
  const out: P[] = []
  const n = Math.max(Math.abs(b[0] - a[0]), Math.abs(b[1] - a[1])) * 2
  for (let i = 0; i <= n; i++) {
    out.push([Math.round(a[0] + ((b[0] - a[0]) * i) / n), Math.round(a[1] + ((b[1] - a[1]) * i) / n)])
  }
  return out
}

class Grid {
  cells = new Map<string, Cell>()
  set(x: number, y: number, c: string) {
    this.cells.set(`${x},${y}`, [x, y, c])
  }
  has(x: number, y: number) {
    return this.cells.has(`${x},${y}`)
  }
  list() {
    return [...this.cells.values()]
  }
}

// The boulder, seen from above: a blocky stone with a lit top face, a shaded lower-right rim and a moss cap.
const ROCK: P[] = [[5, 0.5], [21, 0], [27.5, 5.5], [28, 15.5], [23, 22], [6, 22], [0.5, 16.5], [0, 6]]
const ROCK_TOP: P[] = [[6, 4], [12, 2.5], [19, 3], [23, 6], [21, 12], [13, 14], [7, 12], [4.5, 8]]
const MOSS: P[] = [[7, 3], [13, 1.5], [20, 2.5], [22, 5.5], [18, 7], [14, 6], [10, 7.5], [6.5, 6.5]]
const CRACKS: [P, P][] = [[[14, 9], [18, 13]], [[18, 13], [24, 14]], [[18, 13], [19, 19]], [[14, 9], [9, 15]], [[9, 15], [5, 16]]]

const rock = () => {
  const g = new Grid()
  for (let y = -1; y < 24; y++) {
    for (let x = -1; x < 30; x++) {
      const cx = x + 0.5
      const cy = y + 0.5
      if (!inPoly(cx, cy, ROCK)) {
        continue
      }
      const rim = edge(cx, cy, ROCK)
      if (inPoly(cx, cy, MOSS)) {
        g.set(x, y, rand() < 0.35 ? 'm2' : 'm')
      } else if (rim < 1.3 && cx + cy > 24) {
        g.set(x, y, 'k3')
      } else if (inPoly(cx, cy, ROCK_TOP)) {
        g.set(x, y, rand() < 0.25 ? 'k' : 'k2')
      } else {
        g.set(x, y, rand() < 0.3 ? 'k3' : 'k')
      }
    }
  }
  for (const [a, b] of CRACKS) {
    for (const [x, y] of line(a, b)) {
      if (g.has(x, y)) {
        g.set(x, y, 'x')
      }
    }
  }
  for (const [x, y] of [[16, 10], [11, 11], [21, 9], [8, 9]] as P[]) {
    g.set(x, y, 'c')
  }
  return g.list()
}

// The Fox, seen from above, facing the rock on its left: white muzzle, black ear tips and paws, white tail tip.
const FX = 33
const FY = 7

const ellipse = (g: Grid, cx: number, cy: number, rx: number, ry: number, c: string) => {
  for (let y = Math.floor(cy - ry); y <= cy + ry; y++) {
    for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
      if (((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1) {
        g.set(x, y, c)
      }
    }
  }
}

const poly = (g: Grid, pts: P[], c: string) => {
  for (let y = -6; y < 16; y++) {
    for (let x = -4; x < 30; x++) {
      if (inPoly(x + 0.5, y + 0.5, pts)) {
        g.set(x, y, c)
      }
    }
  }
}

const fox = () => {
  const g = new Grid()
  for (const [x, y] of [[10, 1], [10, 0], [16, 1], [16, 0], [10, 10], [10, 11], [16, 10], [16, 11]] as P[]) {
    g.set(x, y, 'kk')
  }
  ellipse(g, 13.5, 5.5, 5.2, 3.6, 'o')
  for (let x = 10; x <= 17; x++) {
    g.set(x, 5, x % 2 === 0 ? 'od' : 'od2')
  }
  ellipse(g, 5, 5.5, 3.9, 3.7, 'o')
  poly(g, [[-2, 5.5], [3, 3.2], [3, 7.8]], 'w')
  poly(g, [[3.5, 2.6], [5.5, -2.5], [8.5, 2.2]], 'o')
  poly(g, [[3.5, 8.4], [5.5, 13.5], [8.5, 8.8]], 'o')
  for (const [x, y] of [[-2, 5], [5, -2], [5, -1], [5, 12], [5, 11]] as P[]) {
    g.set(x, y, 'kk')
  }
  for (const [x, y] of [[2, 3], [2, 7]] as P[]) {
    g.set(x, y, 'e')
  }
  return g.list()
}

const tail = () => {
  const g = new Grid()
  const pts: P[] = [[18, 5.5], [21.5, 6.5], [24.5, 5.5], [26.5, 3], [27, -0.5]]
  for (let i = 0; i < pts.length - 1; i++) {
    for (let k = 0; k <= 12; k++) {
      const t = k / 12
      const [ax, ay] = pts[i]!
      const [bx, by] = pts[i + 1]!
      const cx = ax + (bx - ax) * t
      const cy = ay + (by - ay) * t
      const r = 1.3 + Math.sin(((i + t) / (pts.length - 1)) * Math.PI) * 0.9
      const c = i === pts.length - 2 && t > 0.3 ? 'w' : 'o'
      for (let y = Math.floor(cy - r); y <= cy + r; y++) {
        for (let x = Math.floor(cx - r); x <= cx + r; x++) {
          if ((x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= r * r) {
            g.set(x, y, c)
          }
        }
      }
    }
  }
  return g.list()
}

const offset = (cells: Cell[], dx: number, dy: number): Cell[] => cells.map(([x, y, c]) => [x + dx, y + dy, c])

// The chop: gold light along the cracks, shards flying out in six directions and green cash rising.
const glow = () => {
  const g = new Grid()
  for (const [a, b] of CRACKS) {
    for (const [x, y] of line(a, b)) {
      g.set(x, y, rand() < 0.5 ? 'f1' : 'f2')
    }
  }
  return g.list()
}

const shards = (dir: number) => {
  const g = new Grid()
  const a = (dir / 6) * Math.PI * 2 + 0.3
  for (let i = 0; i < 6; i++) {
    const r = 3 + rand() * 6
    const s = a + (rand() - 0.5) * 0.8
    g.set(Math.round(14 + Math.cos(s) * r), Math.round(11 + Math.sin(s) * r), rand() < 0.5 ? 'k2' : rand() < 0.5 ? 'k' : 'm2')
  }
  return g.list()
}

const cash = () => {
  const g = new Grid()
  for (let i = 0; i < 10; i++) {
    g.set(Math.round(6 + rand() * 18), Math.round(-2 - rand() * 6), rand() < 0.5 ? 'g1' : 'g2')
  }
  return g.list()
}

const square = (x: number, y: number) => `M${x * S} ${y * S}h${T}v${T}h-${T}z`

const paths = (cells: Cell[]) => {
  const by = new Map<string, string>()
  for (const [x, y, c] of cells) {
    by.set(c, (by.get(c) ?? '') + square(x, y))
  }
  return [...by].map(([c, d]) => `<path class="${c}" d="${d}"/>`).join('')
}

const glyphs = (cells: Cell[], set = GLYPHS, keep = 0.55) =>
  cells
    .filter(() => rand() < keep)
    .map(([x, y, c]) => `<text class="g${c}" x="${x * S + T / 2}" y="${y * S + 11}">${set[Math.floor(rand() * set.length)]}</text>`)
    .join('')

const layer = (cells: Cell[], cls: string) => `<g class="${cls}">${paths(cells)}${glyphs(cells)}</g>`

const shadow = (cells: Cell[]) => `<path class="sh" d="${cells.map(([x, y]) => square(x, y)).join('')}"/>`

const meadow = () => {
  let out = ''
  for (let i = 0; i < 12; i++) {
    const cx = Math.floor(rand() * 96) + 2
    const cy = Math.floor(rand() * 58) + 2
    let d = ''
    for (let k = 0; k < 4 + Math.floor(rand() * 5); k++) {
      d += square(cx + k, cy + (k % 3 === 0 ? 1 : 0))
    }
    out += `<path class="patch s${i % 4}" d="${d}"/>`
  }
  for (let i = 0; i < 34; i++) {
    const x = Math.floor(rand() * 100)
    const y = Math.floor(rand() * 62)
    const kind = i % 7 === 0 ? 'flower' : i % 5 === 0 ? 'pebble' : 'tuft'
    const ch = kind === 'flower' ? '*' : kind === 'pebble' ? ':' : GRASS[i % GRASS.length]
    out += `<g class="${kind} s${i % 4}"><path d="${square(x, y)}"/><text x="${x * S + T / 2}" y="${y * S + 11}">${ch}</text></g>`
  }
  return out
}

const R = rock()
const FB = offset(fox(), FX, FY)
const FT = offset(tail(), FX, FY)

const MEADOW = meadow()
const SHADOW = `<g class="shadow">${shadow(R)}${shadow(FB)}${shadow(FT)}</g>`
const ROCK_LAYER = layer(R, 'rock')
const FOX_LAYER = `<g class="fox">${layer(FB, '')}${layer(FT, 'tail')}</g>`
const CHOP = `<g class="chop">${layer(glow(), 'crack')}${[0, 1, 2, 3, 4, 5].map(d => layer(shards(d), `shard d${d}`)).join('')}<g class="cash">${paths(cash())}${glyphs(cash(), ['$'], 1)}</g></g>`

const STYLE = `
  .field-top { stop-color: #6fd04f; }
  .field-low { stop-color: #3a9a2a; }
  .grid { stroke: #ffffff; stroke-opacity: 0.1; }
  .patch { fill: #2f8a22; opacity: 0.35; }
  .tuft path { fill: #2b7d1f; opacity: 0.4; } .tuft text { fill: #c9f5a8; opacity: 0.55; }
  .flower path { fill: #fff6d8; opacity: 0.7; } .flower text { fill: #e8a317; }
  .pebble path { fill: #a3a3a8; opacity: 0.7; } .pebble text { fill: #e8e8ea; }
  .sh { fill: #1d5a14; opacity: 0.38; }
  .k { fill: #8a8a90; } .gk { fill: #d6d6da; }
  .k2 { fill: #b4b4b9; } .gk2 { fill: #6c6c72; }
  .k3 { fill: #5f5f65; } .gk3 { fill: #a9a9ae; }
  .x { fill: #2a2a2e; } .gx { fill: #5f5f65; }
  .c { fill: #d6f4ff; } .gc { fill: #00aaff; }
  .m { fill: #2fae1c; } .gm { fill: #9cf07e; }
  .m2 { fill: #4fd33a; } .gm2 { fill: #1d6e12; }
  .o { fill: #ff730f; } .go { fill: #a84604; }
  .od { fill: #c95608; } .god { fill: #ffb27a; }
  .od2 { fill: #d96210; } .god2 { fill: #ffb27a; }
  .w { fill: #f5f5f5; } .gw { fill: #b0a090; }
  .kk { fill: #191919; } .gkk { fill: #6b6b6b; }
  .e { fill: #191919; } .ge { fill: #ffffff; }
  .f1 { fill: #fff27a; } .gf1 { fill: #e07a00; }
  .f2 { fill: #ffb800; } .gf2 { fill: #8a4b00; }
  .g1 { fill: #00d84a; } .gg1 { fill: #e9ffe9; }
  .g2 { fill: #13b347; } .gg2 { fill: #e9ffe9; }
  text { font-family: ui-monospace, Menlo, Consolas, monospace; font-size: 10px; font-weight: 700; text-anchor: middle; }

  @media (prefers-color-scheme: dark) {
    .field-top { stop-color: #173a1c; }
    .field-low { stop-color: #0a1e0f; }
    .grid { stroke-opacity: 0.06; }
    .patch { fill: #24552a; opacity: 0.4; }
    .tuft path { fill: #2a5f2c; } .tuft text { fill: #8fd18a; opacity: 0.4; }
    .flower path { fill: #c9d8ff; opacity: 0.5; } .flower text { fill: #ffe234; }
    .pebble path { fill: #6a6a6f; opacity: 0.6; }
    .sh { fill: #000a03; opacity: 0.5; }
  }

  .tuft, .flower, .patch { animation: sway 7s ease-in-out infinite; }
  .s1 { animation-delay: -1.8s; } .s2 { animation-delay: -3.5s; } .s3 { animation-delay: -5.2s; }
  .shadow { transform: translate(10px, 12px); }
  .tail { transform-box: fill-box; transform-origin: 0% 60%; animation: wag 2.6s ease-in-out infinite; }
  .ge { animation: blink 5s infinite; }

  .chopping .rock { animation: shake 0.45s steps(3) 2; }
  .chopping .fox { animation: hop 0.6s ease-out 2; }
  .crack { animation: flash 4.2s ease-out forwards; }
  .shard { opacity: 0; animation: 1.6s cubic-bezier(.2,.7,.3,1) 0.15s forwards; }
  .d0 { animation-name: s0; } .d1 { animation-name: s1; } .d2 { animation-name: s2; }
  .d3 { animation-name: s3; } .d4 { animation-name: s4; } .d5 { animation-name: s5; }
  .cash { opacity: 0; animation: cash 3.6s ease-out 0.4s forwards; }

  @keyframes sway { 0%, 100% { opacity: 0.2; } 50% { opacity: 0.7; } }
  @keyframes wag { 0%, 100% { transform: rotate(-6deg); } 50% { transform: rotate(8deg); } }
  @keyframes blink { 0%, 93%, 97%, 100% { opacity: 1; } 95% { opacity: 0; } }
  @keyframes shake { 0% { transform: translate(-4px, 0); } 50% { transform: translate(4px, 2px); } 100% { transform: translate(0, 0); } }
  @keyframes hop { 0%, 100% { transform: translate(0, 0); } 40% { transform: translate(6px, -10px); } }
  @keyframes flash { 0% { opacity: 0; } 8% { opacity: 1; } 70% { opacity: 1; } 100% { opacity: 0; } }
  @keyframes cash { 0% { opacity: 0; transform: translate(0, 40px); } 15% { opacity: 1; } 75% { opacity: 1; } 100% { opacity: 0; transform: translate(0, -60px); } }
  ${[0, 1, 2, 3, 4, 5]
    .map(d => {
      const a = (d / 6) * Math.PI * 2 + 0.3
      return `@keyframes s${d} { 0% { opacity: 1; transform: translate(0, 0); } 70% { opacity: 1; } 100% { opacity: 0; transform: translate(${Math.round(Math.cos(a) * 150)}px, ${Math.round(Math.sin(a) * 150)}px); } }`
    })
    .join('\n  ')}

  .place { transform: translate(180px, 330px); }
  @media (max-aspect-ratio: 1/1) {
    .place { transform: translate(600px, 320px) scale(0.6); }
  }
`

export const scene = (chopping: boolean) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 1000" preserveAspectRatio="xMidYMid slice">
<style>${STYLE}</style>
<defs>
  <linearGradient id="field" x1="0" y1="0" x2="0.3" y2="1">
    <stop offset="0" class="field-top"/>
    <stop offset="1" class="field-low"/>
  </linearGradient>
  <pattern id="tiles" x="0" y="0" width="${S}" height="${S}" patternUnits="userSpaceOnUse">
    <path class="grid" d="M${S} 0V${S}H0" fill="none" stroke-width="1"/>
  </pattern>
</defs>
<rect x="0" y="0" width="1600" height="1000" fill="url(#field)"/>
<rect x="0" y="0" width="1600" height="1000" fill="url(#tiles)"/>
${MEADOW}
<g class="place${chopping ? ' chopping' : ''}">${SHADOW}${ROCK_LAYER}${FOX_LAYER}${chopping ? CHOP : ''}</g>
</svg>`
