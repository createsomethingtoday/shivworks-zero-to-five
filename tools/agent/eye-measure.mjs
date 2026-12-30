// A picture can show a hard edge. Only a pair of pixels on the same ground,
// of nearly the same hue, is even a candidate for a shadow.
const round = n => Math.round(n * 1000) / 1000
const ratio = (a, b) => (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05)
const linear = Array.from({ length: 256 }, (_, v) => v < 11 ? v / 3294.6 : ((v / 255 + 0.055) / 1.055) ** 2.4)
const mid = a => a.length ? round(a.sort((x, y) => x - y)[a.length >> 1]) : null
const where = (x, y) => (['top', 'middle', 'bottom'][Math.min(2, Math.floor(3 * y))] + ' ' + ['left', 'centre', 'right'][Math.min(2, Math.floor(3 * x))])

// Thresholds are on displayed pixels, except contrast, which uses linear light.
// See eye.test.mjs for the controls that straddle them.
export const limits = {
  black: [0.58, 'over half the view and its centre are in the bottom 8% of the display range'],
  white: [0.52, 'over half the view is in the top 4% of the display range'],
  colours: [4, 'fewer than four substantial colour bins, only with a nearly empty picture'],
  empty: [0.86, 'less than one tile in seven breaks up the backdrop of a menu'],
  bare: [0.22, 'one fifth of the whole picture is smooth exposed terrain'],
  even: [0.48, 'about half the ground stays uniform after averaging out fine grain'],
  kinds: [3, 'fewer than three kinds nearby, supporting evidence only'],
  gone: [60, 'the agent has seen a full second without the player in view'],
  hidden: [180, 'the agent reports three seconds hidden, or 24 ticks behind a wall'],
  height: [0.055, 'under 30 pixels tall at 540p makes a following character hard to read'],
  contrast: [1.35, 'half the silhouette barely separates from its immediate surround'],
  hardness: [0.003, 'a sharp step in one pixel repeated over at least several long edges'],
  darkness: [0.56, 'the darker side loses over half the brightness in the same hue'],
  faces: [3, 'more than a body, a display and an accent face on one screen'],
  cut: [0, 'player touches the frame or the interface reports clipping. Other edge objects are listed only'],
  overlap: [2, 'the interface allows two pixels of rounding in each direction'],
  words: [4.5, 'the interface asks 4.5:1 for small text and 3:1 for large text']
}

export function measure({ px, w, h }, mask) {
  const n = w * h, Y = new Uint8Array(n), lum = new Float32Array(n), bins = new Uint32Array(4096)
  const { ids, classes, player } = mask ?? {}
  const ground = new Uint8Array(n), cols = 24, rows = 14
  const tiles = Array.from({ length: cols * rows }, () => ({ count: 0, floor: 0, sum: 0, sum2: 0, edge: 0, cells: new Float64Array(16), counts: new Uint32Array(16) }))
  let centre = 0, unlit = 0, black = 0, white = 0, floor = 0, sky = 0, x0 = w, y0 = h, x1 = -1, y1 = -1
  for (let p = 0; p < n; p++) {
    const i = p * 4, r = px[i], g = px[i + 1], b = px[i + 2]
    const v = Y[p] = Math.round(0.213 * r + 0.715 * g + 0.072 * b)
    lum[p] = 0.213 * linear[r] + 0.715 * linear[g] + 0.072 * linear[b]
    bins[(r >> 4) * 256 + (g >> 4) * 16 + (b >> 4)]++
    if (v <= 20) black++
    if (v >= 245) white++
    if (ids) {
      if (!ids[p]) sky++
      if (classes.get(ids[p]) === 'ground') { ground[p] = 1; floor++ }
    }
  }
  const border = [], shadows = [], strokes = []
  const back = mask?.backdrop?.w === w && mask.backdrop.h === h ? mask.backdrop.px : null
  // Narrow strokes that appeared over the world. An outline or an icon may
  // contribute too, so we flag words only when Ui.check confirms the fault.
  if (back) for (let y = 0; y < h; y++) for (let x = 3; x < w - 3; x++) {
    const p = y * w + x, i = p * 4
    const paper = 0.213 * linear[back[i]] + 0.715 * linear[back[i + 1]] + 0.072 * linear[back[i + 2]]
    if (ratio(lum[p], paper) < 1.1) continue
    const d = Y[p] - Y[p - 3], e = Y[p] - Y[p + 3]
    if (d * e > 0 && Math.min(Math.abs(d), Math.abs(e)) > 12) strokes.push(ratio(lum[p], paper))
  }
  function compare(p, q, room) {
    if (player && (ids[p] === player) !== (ids[q] === player)) {
      // Neighbouring antialiased pixels both contain the figure. Step away
      // from the edge, but never into another object or across a narrow limb.
      const step = (p - q) * Math.min(3, room)
      const a = ids[p + step] === ids[p] ? p + step : p
      const b = ids[q - step] === ids[q] ? q - step : q
      border.push(ratio(lum[a], lum[b]))
    }
    if (!ground[p] || ids[p] !== ids[q] || Math.abs(Y[p] - Y[q]) < 38) return
    const hi = Math.max(Y[p], Y[q]), lo = Math.min(Y[p], Y[q])
    if (lo < 6) return
    for (let k = 0; k < 3; k++) if (Math.abs(px[p * 4 + k] / Y[p] - px[q * 4 + k] / Y[q]) > 0.22) return
    shadows.push(1 - lo / hi)
  }
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const p = y * w + x, v = Y[p], t = tiles[Math.floor(y * rows / h) * cols + Math.floor(x * cols / w)]
    if (x >= w / 3 && x < w * 2 / 3 && y >= h / 3 && y < h * 2 / 3) { centre++; if (v <= 20) unlit++ }
    if (ground[p]) {
      const cell = (Math.floor(y * rows * 4 / h) % 4) * 4 + Math.floor(x * cols * 4 / w) % 4
      t.cells[cell] += v; t.counts[cell]++
    }
    t.count++; t.floor += ground[p]; t.sum += v; t.sum2 += v * v
    if (x && Math.abs(v - Y[p - 1]) > 10 || y && Math.abs(v - Y[p - w]) > 10) t.edge++
    if (player && ids[p] === player) { x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y) }
    if (ids) { if (x) compare(p, p - 1, Math.min(x - 1, w - 1 - x)); if (y) compare(p, p - w, Math.min(y - 1, h - 1 - y)) }
  }
  let empty = 0, bare = 0, at = 0, best = 0
  for (const [i, t] of tiles.entries()) {
    // One soft gradient is not texture. Ignore a few specks within a quiet tile.
    if (!t.count) continue
    if (t.edge / t.count <= 0.025 && t.sum2 / t.count - (t.sum / t.count) ** 2 <= 49) empty += t.count
    // Pebbles printed on a flat texture give just as many sharp edges as
    // flowers. Count exposed ground first and judge evenness one scale up.
    if (t.floor < t.count * 0.9) continue
    let sum = 0, sum2 = 0, count = 0
    for (let j = 0; j < 16; j++) if (t.counts[j]) {
      const mean = t.cells[j] / t.counts[j]
      sum += mean; sum2 += mean * mean; count++
    }
    if (sum2 / count - (sum / count) ** 2 < 64) {
      bare += t.floor
      if (t.floor > best) { best = t.floor; at = i }
    }
  }
  // A tree or house crossing an edge is common framing. Keep a list for
  // inspection, but reserve a finding for the player or the interface.
  const atEdge = new Map()
  if (ids) {
    const touch = (p, side) => {
      const id = ids[p], kind = classes.get(id)
      if (!id || !kind || ['ground', 'water', 'road', 'unsaid'].includes(kind)) return
      if (!atEdge.has(id)) atEdge.set(id, { id, kind, sides: [] })
      const sides = atEdge.get(id).sides
      if (!sides.includes(side)) sides.push(side)
    }
    for (let x = 0; x < w; x++) { touch(x, 'top'); touch(n - w + x, 'bottom') }
    for (let y = 0; y < h; y++) { touch(y * w, 'left'); touch((y + 1) * w - 1, 'right') }
  }
  const hero = x1 < 0 ? null : { box: [x0, y0, x1, y1], height: round((y1 - y0 + 1) / h), contrast: mid(border),
    cut: x0 === 0 || y0 === 0 || x1 === w - 1 || y1 === h - 1, where: where((x0 + x1) / (2 * w), (y0 + y1) / (2 * h)) }
  return { strokeContrast: strokes.length >= 32 ? mid(strokes) : null, black: round(black / n), centreBlack: round(unlit / centre), white: round(white / n), colours: bins.filter(k => k >= n / 1000).length, empty: round(empty / n),
    edgeObjects: ids ? [...atEdge.values()] : null, skyOrBackground: ids ? round(sky / n) : null, hero,
    ground: !ids ? null : { share: round(floor / n), bare: round(bare / n), even: floor ? round(bare / floor) : null,
      where: best ? where((at % cols + 0.5) / cols, (Math.floor(at / cols) + 0.5) / rows) : null,
      hardness: floor ? round(shadows.length / floor) : null, darkness: mid(shadows) } }
}
