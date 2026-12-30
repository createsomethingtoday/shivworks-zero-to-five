// node --test tools/agent/test/looks.test.mjs: the looks for running games in library/styles, as text: faults that only a shader compiler of one browser would find, or nobody.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { existsSync, readFileSync, readdirSync } from 'node:fs'
import { join } from 'node:path'
import { ROOT } from '../core.mjs'

const LIB = join(ROOT, 'library/styles'), text = f => readFileSync(join(LIB, f), 'utf8'), names = (t, r) => [...t.matchAll(r)].map(m => m[1])
const engine = ['game', 'camera'].map(f => readFileSync(join(ROOT, `engine/style/${f}.blood`), 'utf8')).join('\n'), known = [...names(engine, /^"?([a-z]+)\|[nc]\|/gm), 'ground', 'paper', 'ink', 'main', 'second', 'accent', 'light', 'dark']
/// The text of a shader with all that it takes in.
const full = (f, seen = []) => { assert.ok(!seen.includes(f), `${f} takes itself in`); return text(f).replace(/^\/\/@with +(\S+)$/gm, (_, w) => { assert.ok(existsSync(join(LIB, w)), `${f}: there is no ${w}`); return full(w, [...seen, f]) }) }
const looks = readdirSync(LIB).filter(f => f.endsWith('.style') && /^(game|camera)\b/m.test(text(f))).map(f => f.slice(0, -6))

test('there are looks, and the engine\'s settings were found', () => { assert.ok(looks.length >= 11, looks.join()); assert.ok(known.includes('calm') && known.includes('warm') && known.includes('bend'), known.join()) })
for (const l of looks) test(l, () => {
  const s = text(`${l}.style`), code = full(`${names(s, /^(?:game|camera)\b.*\bshader=([a-z0-9-]+)/gm)[0]}.wgsl`), own = names(s, /^own ([a-z]+)=/gm)
  for (const m of s.matchAll(/^own ([a-z]+)=(-?[\d.]+) (-?[\d.]+) (-?[\d.]+) (\S.*)$/gm)) assert.ok(+m[3] <= +m[2] && +m[2] <= +m[4], `${m[1]} lies outside of its bounds`)
  const used = new Set(names(code, /\bLOOK_([A-Z]+)\b/g).map(n => n.toLowerCase()))
  for (const n of used) assert.ok(known.includes(n) || own.includes(n), `LOOK_${n.toUpperCase()} is no setting`)
  // `strength` is taken off the others before a shader sees them.
  for (const n of own) if (n !== 'strength') assert.ok(used.has(n), `nothing reads the setting ${n}`)
  // The text stands in every shader of a game: a plain name would clash with one of theirs.
  for (const n of names(code, /\bfn\s+(\w+)/g)) assert.match(n, /^(look|hand|ink)_/, `${n} needs a prefix of its own`)
  const [drawn, shot = ''] = code.split('//@shot'), light = drawn.split('//@page')[0], page = drawn.split('//@page')[1] ?? ''
  if (/^camera\b/m.test(s)) assert.match(shot, /\bfn look_shot\(q: Shot\) -> vec3f/, 'a camera has a function look_shot behind //@shot')
  for (const half of [light, page, shot]) { const fns = names(half, /\bfn\s+(\w+)/g); assert.equal(new Set(fns).size, fns.length, 'a function is there twice') }
  for (const half of [page, shot]) assert.doesNotMatch(half, /\bbones[._]/, 'a finished picture knows nothing of the world')
  // Chrome refuses derivatives behind an `if` unless the function says that it means them.
  for (const m of code.matchAll(/^(.*?)\bfn\s+(\w+)[^\n]*(?:\n(?!\}|.*\bfn\s).*)*/gm)) if (/\b(fwidth|dpd[xy])\w*\(/.test(m[0])) assert.match(m[1], /derivative_uniformity/, `${m[2]} takes derivatives`)
})
