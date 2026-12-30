// What a log says about shaders that were refused, as places in the game's own files, and whether a browser would take the shaders of a native run.
import { createHash } from 'node:crypto'
import { existsSync, readFileSync, readdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { ROOT, rel } from './core.mjs'
import { sources } from '../wasm/held.mjs'
import { driver, installed, launch } from '../browser.mjs'
import { mistakes, told as counted } from './told.mjs'

/// A line of WGSL without its comment and with single spaces: a browser build has its shaders without comments.
const bare = l => l.replace(/\/\/.*$/, '').replace(/\s+/g, ' ').trim()
const text = f => { try { return readFileSync(f, 'utf8') } catch { return '' } }, code = f => /\.(blood|wgsl|txt)$/.test(f) && !/[/_]tests?\.blood$/.test(f)
const below = dir => existsSync(dir) ? readdirSync(dir, { withFileTypes: true }).flatMap(e => e.name === 'third_party' ? [] : e.isDirectory() ? below(join(dir, e.name)) : code(e.name) ? [join(dir, e.name)] : []) : []
/// Finds lines of shaders: first in what the game is made of, then in the engine. Reads nothing before it is asked.
function finder(game) {
  const lists = [() => (sources(game) ?? []).filter(code), () => below(join(ROOT, 'engine'))], read = []
  const look = (k, want) => {
    read[k] ??= lists[k]().map(f => [rel(f).replaceAll('\\', '/'), text(f).split('\n').map(bare)])
    // A short shader may stand in one line of a string, with \n in it.
    for (const same of [l => l === want, l => want.length > 7 && l.includes(want)]) for (const [f, all] of read[k]) { const i = all.findIndex(same); if (i >= 0) return `${f}:${i + 1}` }
    return ''
  }
  return { own: l => { const w = bare(l); return /\w/.test(w) ? look(0, w) : '' }, any: l => { const w = bare(l); return /\w/.test(w) ? look(0, w) || look(1, w) : '' } }
}
const ADVICE = [
  [/must only be called from uniform control flow/, 'work it out before the `if`, the loop or the early `return`, and use the result inside; or read the texture with textureSampleLevel or textureSampleGrad. Where a wrong value at the border does no harm: `@diagnostic(off, derivative_uniformity)` in front of the `fn`'],
  [/mixing '.*' and '.*' requires parenthesis/, 'put parentheses round the inner operation']
]
const FOLLOWS = /is invalid due to a previous error|with '[^']*' label is invalid|^\[bones gpu\] (pipeline \d+ could not be compiled|submit: command \d+ at word|bad handle)/
/// The [line of the shader, what is said of it] of a message, by Tint (browsers), by Naga (natively) or by `mat`.
function parts(block) {
  const l = block.split('\n'), out = []
  for (let i = 0; i < l.length; i++) {
    const tint = /:\d+:\d+ (?:error|note|warning): (.*)$/.exec(l[i]), naga = /^\s*\d+ │ (?:[│╭╰]\s)?(.*)$/.exec(l[i]), ours = /^ {2}\| (.*)$/.exec(l[i])
    // Naga shows the lines around too; what it means is underlined.
    if (tint) out.push([l[i + 1] ?? '', tint[1]]); else if (naga && /\^/.test(l[i + 1] ?? '')) out.push([naga[1], /\^+ (.*)$/.exec(l[i + 1])?.[1] ?? '']); else if (ours) out.push([ours[1], ''])
  }
  return out
}
const short = (s, n = 200) => s.length > n ? s.slice(0, n) + '…' : s
/// One message about a shader as "file:line: reason", the line, what led there, and what to write instead; the message itself when none of its lines is found.
function told(block, find) {
  const all = parts(block); if (!all.length) return block
  const at = all.map(p => find.any(p[0])); if (!at.some(Boolean)) return block
  const quiet = block.startsWith('[bones] shader refused: '), head = block.split('\n')
  const cause = head.filter(l => /^\s*= \S/.test(l)).at(-1)?.replace(/^\s*= /, '')
  const why = quiet && !/Validation Error/.test(head[0]) ? head[0].slice(24).replace(/^wgsl:\d+:\d+ /, '') : cause?.replace(/value \[\d+\] doesn't match the type \[\d+\]/, 'has the wrong type') ?? /error: (.*)$/m.exec(block)?.[1] ?? head.find(l => /error|expected|unknown|invalid/i.test(l) && !/^\[bones gpu\] Validation Error$/.test(l))?.trim() ?? head[0]
  // The game's own line comes first, whatever the compiler begins with.
  const k = Math.max(0, all.findIndex(p => find.own(p[0]))), advice = ADVICE.find(a => a[0].test(block))?.[1]
  return [`${at[k] || at.find(Boolean)}: shader refused: ${short(why, 400)}`, `    ${short(all[k][0].trim())}`,
    // Where it is the game's own line, what the engine did with it helps nobody.
    ...all.flatMap((p, i) => i !== k && at[i] && p[1] && p[1] !== why && (/^engine\//.test(at[k]) || !/^engine\//.test(at[i])) ? [`    ${at[i]}: ${short(p[1])}`] : []), advice && `    write instead: ${advice}`].filter(Boolean).join('\n')
}
/// Messages of a log, each once, causes before what follows from them: `blocks` are those of `troubles`, in their order.
export function causes(blocks, game) {
  const gpu = b => /^\[bones( gpu)?\] /.test(b), follows = b => FOLLOWS.test(b), root = blocks.some(b => gpu(b) && !follows(b)), find = finder(game), out = [], seen = new Set(); let after = 0
  for (const b of blocks) {
    if (root && follows(b)) { after++; continue }
    // The same fault in several shaders differs only in its line numbers.
    const s = gpu(b) ? told(b, find) : b, key = s.replace(/:\d+:\d+|^\s*\d+ │/gm, ''); if (!seen.has(key)) { seen.add(key); out.push(s) }
  }
  if (after && out.length) { const i = out.findLastIndex(b => /shader refused|\[bones gpu\]/.test(b)); out[i] += `\n    ${after} other GPU error${after > 1 ? 's' : ''} only follow${after > 1 ? '' : 's'} from this` }
  return out
}

/// What a log says that must not be overlooked: GPU errors, traps, page errors, whatever the author has to mend (`app.mistake`: a word, a name, a file), and models that are missing or white.
export const TROUBLE = /\[bones gpu\]|^\[bones\] shader refused|^mistake: |^blood (trap|failure)|page error|^bones: cannot|^asset: .*\.(fbx|glb|gltf|obj|stl|ply|bvh): (?!warning: )|^asset: .*: warning: texture .*(was not found|save it as)/i
/// A shader that does not compile says so in several lines: they stay together, as the first names only the kind of the error.
/// Causes come first, and errors that only follow from one are counted, not listed. What the author has to mend comes last, all of it, with how often it was said.
export function troubles(log, game) {
  const all = log.split('\n'), out = [], seen = new Set()
  for (let i = 0; i < all.length; i++) {
    if (!TROUBLE.test(all[i]) || all[i].startsWith('mistake: ')) continue
    const more = [], tells = /^\[bones( gpu)?\] \S/.test(all[i]); if (tells) for (let k = i + 1; k < all.length && more.length < 24 && !/^\[|^\w+: /.test(all[k]); k++) if (all[k].trim() && !/^\s*[│|]\s*$/.test(all[k])) more.push(all[k])
    const b = [all[i], ...more].join('\n'); if (seen.has(b)) continue
    seen.add(b); out.push(b)
  }
  const told = causes(out, game); return [...told.length > 10 ? [...told.slice(0, 10), `and ${told.length - 10} more`] : told, ...counted(mistakes(log))]
}

/// The texts in a file that BONES_SHADERS named, each once.
export function shown(file) {
  let b; try { b = readFileSync(file) } catch { return [] }
  const all = new Set(); for (let i = 0; i < b.length;) { const z = b.indexOf(10, i), n = +b.toString('latin1', i, z); if (z < 0 || !(n >= 0)) break; all.add(b.toString('utf8', z + 1, z + 1 + n)); i = z + 1 + n } return [...all]
}
/// Compiles each text as a browser does. A message or '' for each, or null where no page gets a graphics card.
export async function compile(texts) {
  const b = await launch(); try {
    const p = await b.newPage(); await p.route('https://shaders.invalid/', r => r.fulfill({ contentType: 'text/html', body: '' })); await p.goto('https://shaders.invalid/')
    return await p.evaluate(async texts => {
      // A browser that has just started may need to be asked again.
      let A = null; for (let i = 0; i < 20 && navigator.gpu && !A; i++) { A = await navigator.gpu.requestAdapter({ powerPreference: 'high-performance' }); if (!A) await new Promise(r => setTimeout(r, 100)) }
      const D = await A?.requestDevice({ requiredFeatures: [...A.features] }); if (!D) return null
      return Promise.all(texts.map(code => { D.pushErrorScope('validation'); D.createShaderModule({ code }); return D.popErrorScope().then(e => e?.message ?? '') }))
    }, texts)
  } finally { await b.close() }
}
/// What a browser would refuse of the shaders of a native run, for those that hold lines of the game's own: the driver of a graphics card forgives more. Only texts
/// that are new cost anything: 1 to 2 s together. `keep` is the file that remembers the good ones.
export async function browserRules(game, file, keep) {
  const own = holdsOwn(game), texts = shown(file).filter(own); if (!texts.length) return []
  const mark = t => createHash('sha256').update(t).digest('hex').slice(0, 20), who = (() => { try { return JSON.parse(readFileSync(join(ROOT, 'node_modules/playwright-core/package.json'), 'utf8')).version } catch { return '' } })()
  let good = {}; try { const k = JSON.parse(readFileSync(keep, 'utf8')); if (k.who === who) good = k.good } catch { /* the first time */ }
  const fresh = texts.filter(t => !good[mark(t)]); if (!fresh.length) return []
  const cannot = why => [{ note: `the game's own shaders were not tried by the rules of a browser, which are stricter: ${why}` }]
  if (!driver()) return cannot('do `npm ci`'); if (!installed()) return cannot('do `npx playwright-core install chromium`')
  let said; try { said = await compile(fresh) } catch (e) { return cannot(`the browser did not start (${String(e.message).split('\n')[0]})`) }
  if (!said) return cannot('the browser finds no graphics card here')
  fresh.forEach((t, i) => { if (!said[i]) good[mark(t)] = 1 }); writeFileSync(keep, JSON.stringify({ who, good: Object.fromEntries(Object.entries(good).slice(-2000)) }))
  return causes(said.filter(Boolean).map(m => '[bones gpu] ' + m), game).map(m => m.replace(': shader refused: ', ': natively this shader runs, but a browser refuses it: '))
}
/// Whether a text holds a line that stands in the game's files and in none of the engine's shaders.
function holdsOwn(game) {
  const mine = new Set((sources(game) ?? []).filter(code).flatMap(f => text(f).split(/\n|\\n|"/).map(bare)).filter(l => l.length > 11 && /[;{]/.test(l)))
  const engine = new Set(below(join(ROOT, 'engine')).flatMap(f => text(f).split(/\n|\\n|"/).map(bare))), only = new Set([...mine].filter(l => !engine.has(l)))
  return t => t.split('\n').some(l => only.has(bare(l)))
}
