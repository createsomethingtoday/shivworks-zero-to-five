// Sizes in a model recipe that were most likely meant otherwise: a radius for a width, half a height for the whole, the middle of a shape for its foot, centimetres for metres.
// Nothing here is a fault for certain, so it is said as a hint: what was read, and what to write when the other was meant.
import { readFileSync } from 'node:fs'

/// What the numbers of each basic shape are, one line each. `bones model guide` ends with these, and tools/agent/test/scale.test.mjs measures them.
export const SIZES = {
  box: 'box (x,y,z)      whole sizes',
  wedge: 'wedge (x,y,z)    whole sizes, tall at the front',
  ball: 'ball r           half the width',
  cylinder: 'cylinder r h     radius, WHOLE height; a rod, pole or disc too',
  cone: 'cone r h         radius of the foot, whole height, tip up',
  capsule: 'capsule r h      radius, whole height with its round ends',
  tube: 'tube r inner h   outer radius, radius of the hole, whole height',
  torus: 'torus r tube     radius to the middle of the tube, radius of the tube',
  prism: 'prism sides r h  radius to a corner, whole height',
  pyramid: 'pyramid r h      radius to a corner (1.41 r wide), whole height'
}
export const sizes = `Numbers; at= is the MIDDLE of a shape: on the ground is at=(0,h/2,0), or on=PART.top
${Object.values(SIZES).map(l => '  ' + l).join('\n')}`

const ROUND = ['cylinder', 'cone', 'capsule', 'tube', 'ball'], HIGH = { box: 1, cylinder: 1, cone: 1, capsule: 1, tube: 2, prism: 2, pyramid: 1, wedge: 1 }
/// Names of things that are longer than wide.
const LONG = /(^|_)(rod|pole|post|stick|leg|mast|shaft|handle|candle|spear|trunk|column|pillar|arm|haft|axle|bar)(_|$)/
const round = x => String(+x.toPrecision(3)), near = (a, b, by) => Math.abs(a - b) <= by

/// The boxes of the parts in an .obj file: { name: [lowest corner, highest corner] }.
export function boxes(obj) {
  const all = {}; let b; for (const l of obj.split('\n')) { if (l.startsWith('o ')) { b = all[l.slice(2).trim()] = [[Infinity, Infinity, Infinity], [-Infinity, -Infinity, -Infinity]]; continue } if (!b || !l.startsWith('v ')) continue; const p = l.split(/\s+/); for (let i = 0; i < 3; i++) { const v = +p[i + 1]; if (v < b[0][i]) b[0][i] = v; if (v > b[1][i]) b[1][i] = v } }
  return all
}
/// The parts of a recipe with plain numbers for sizes: { name, line, shape, nums, rest }.
export function shapes(text) {
  return text.split('\n').flatMap((l, i) => {
    const m = /^\s*([A-Za-z_]\w*):\s+(\w+)\s+(.*)$/.exec(l.replace(/\s#.*$/, '')); if (!m || !SIZES[m[2]]) return []
    const words = m[3].match(/\([^)]*\)|[^\s(]+(?:\([^)]*\))?/g) ?? [], nums = []; for (const w of words) { const n = w.replace(/^\(|\)$/g, '').split(','); if (nums.length && w[0] === '(' || !n.every(x => /^-?[\d.]+$/.test(x))) break; nums.push(...n.map(Number)) }
    return nums.length ? [{ name: m[1], line: i + 1, shape: m[2], nums, rest: m[3], text: l.trim() }] : []
  })
}
/// The hints for a recipe whose parts lie as `at` says.
export function hints(text, at) {
  const list = shapes(text), names = Object.keys(at), said = []; if (names.length < 2) return []
  const size = b => [0, 1, 2].map(i => b[1][i] - b[0][i]), mid = b => [0, 1, 2].map(i => (b[0][i] + b[1][i]) / 2), lineOf = n => list.find(p => p.name === n)?.line ?? list.find(p => n.startsWith(p.name + '_'))?.line, who = n => `\`${n}\`${lineOf(n) ? ` (line ${lineOf(n)})` : ''}`
  for (const p of list) {
    const b = at[p.name], others = names.filter(n => n !== p.name); if (!b || list.filter(q => q.name === p.name).length > 1) continue
    const s = size(b), c = mid(b), rest = others.reduce((a, n) => [a[0].map((v, i) => Math.min(v, at[n][0][i])), a[1].map((v, i) => Math.max(v, at[n][1][i]))], [[Infinity, Infinity, Infinity], [-Infinity, -Infinity, -Infinity]]), big = Math.max(...s), all = Math.max(...size(rest)), args = `${p.shape} ${p.shape === 'box' || p.shape === 'wedge' ? `(${p.nums.join(',')})` : p.nums.join(' ')}`
    const r = p.nums[0] * 2, reads = `\`${args}\` is ${p.shape === 'ball' && p.nums.length === 1 ? `${round(r)} across` : ROUND.includes(p.shape) && p.shape !== 'ball' && p.nums.length > 1 ? `${round(r)} across and ${round(p.nums[HIGH[p.shape]])} long` : `${round(s[0])} wide, ${round(s[1])} high, ${round(s[2])} deep`}`
    // Everything else fits into it many times over.
    if (big > 8 * all) { said.push(`out of scale: ${who(p.name)}: ${reads}, ${Math.round(big / all)} times all other parts together; sizes are metres${p.nums.every(x => x >= 1) ? `, 5 cm is 0.05` : ''}`); continue }
    if (LONG.test(p.name) && ROUND.includes(p.shape) && p.shape !== 'ball' && p.nums.length > 1 && p.nums[0] * 2 > p.nums[HIGH[p.shape]] * 2) { const [r, ...more] = p.nums, h = more.pop(); said.push(`wider than long: ${who(p.name)}: ${reads}; the radius comes first, then the height: for a long one write ${p.shape} ${[h, ...more, r].map(round).join(' ')}`); continue }
    const h = p.nums[HIGH[p.shape]], up = !/\b(from|rot|on|axis|scale|taper|bend)=/.test(p.rest) && h > 0 && near(s[1], h, h * 0.02), over = n => [0, 2].every(i => at[n][0][i] < c[i] && at[n][1][i] > c[i])
    if (ROUND.includes(p.shape) && !/\b(rot|scale|from)=/.test(p.rest)) {
      // As wide as twice the part it shares its axis with, by the very number that is the other's width.
      const twin = others.find(n => { if (!/^(box|wedge)$/.test(list.find(q => q.name === n)?.shape)) return false; const o = at[n], w = size(o); return near(p.nums[0], w[0], w[0] * 0.01) && near(p.nums[0], w[2], w[2] * 0.02) && [0, 2].every(i => near(mid(o)[i], c[i], w[0] * 0.02)) && b[0][1] <= o[1][1] + 0.01 * all && b[1][1] >= o[0][1] - 0.01 * all })
      if (twin) { said.push(`twice as wide: ${who(p.name)}: ${reads}, and ${who(twin)} is ${round(p.nums[0])} wide; the first number is the radius: for the same width write ${round(p.nums[0] / 2)}`); continue }
    }
    if (!up || h < 0.08 * all) continue
    const under = others.filter(over)
    const sunk = under.find(n => near(at[n][1][1], c[1], h * 0.004) && size(at[n])[1] > 0.02 * h), foot = b[0][1] - h / 2
    if (sunk) { said.push(`half sunk: ${who(p.name)}: its middle is at y=${round(c[1])}, the top of ${who(sunk)}, because at= is the middle of a shape; to stand on it: y=${round(c[1] + h / 2)}, or on=${sunk}.top`); continue }
    const below = under.filter(n => at[n][1][1] < b[0][1] - h * 0.02).sort((x, y) => at[y][1][1] - at[x][1][1])[0], touches = others.some(n => [0, 1, 2].every(i => at[n][0][i] <= b[1][i] + 0.002 * all && at[n][1][i] >= b[0][i] - 0.002 * all))
    if (!touches && below && near(at[below][1][1], foot, h * 0.01)) said.push(`half as high: ${who(p.name)}: ${reads}; ${round(h)} is the whole height, and it hangs ${round(h / 2)} above ${who(below)}: write ${round(h * 2)} when half was meant`)
  }
  return said.length > 4 ? [...said.slice(0, 4), `and ${said.length - 4} more parts of this kind`] : said
}
/// The same for a recipe file and the .obj made of it, as lines for an answer.
export const doubts = (recipe, obj) => hints(readFileSync(recipe, 'utf8'), boxes(readFileSync(obj, 'utf8'))).map(l => '- ' + l)
