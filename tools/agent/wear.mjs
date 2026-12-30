// Ordinary words for clothes, jewellery, tools, hair and beards, and what a recipe of a person writes for each in each look: library/words/wear.txt.
import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { ROOT } from './core.mjs'

export const LOOKS = ['facet', 'painted', 'real']
let table
/// { 'hood': { facet: 'hood up=1', painted: …, real: … } }, with "hair curly" and "beard bushy" for what stands behind those words.
export function wear() {
  if (table) return table; table = new Map()
  for (const l of readFileSync(join(ROOT, 'library/words/wear.txt'), 'utf8').split('\n')) {
    if (!l.trim() || l[0] === '#') continue
    const [words, ...rest] = l.split('|').map(s => s.trim()), list = words.split(/\s+/), kind = /^(hair|beard)$/.test(list[0]) ? list.shift() + ' ' : '', of = Object.fromEntries(rest.map(r => /^(\w+): (.*)$/.exec(r).slice(1)))
    for (const w of list) table.set(kind + w, Object.fromEntries(LOOKS.map(k => [k, (of[k] ?? of.any).replace('*', w)])))
  }
  return table
}
const forms = w => { const t = w.toLowerCase().replaceAll('-', '_'); return [t, t.replace(/s$/, ''), t.replace(/e?s$/, ''), t + 's'] }
/// What to write for a word in a look: { line, near, own }: `near` when it is only the nearest there is, `own` when it takes a model of one's own. Nothing when the word is not known,
/// or when the line that was wrong is the very one.
export function meant(word, look, kind = '') {
  for (const f of forms(word)) { const e = wear().get(/^(hair|beard)$/.test(kind) ? `${kind} ${f}` : f)?.[look]; if (e) return { line: e.replace(/^~/, ''), near: e[0] === '~', own: e.startsWith('mesh ') } }
}
/// Looks that write the same are told together; without a look the line holds for all three.
const say = (looks, m) => {
  const l = looks.length === LOOKS.length ? '' : looks.join(' and '); if (m.own) return `${l ? `look ${l} has none` : 'there is none'}: as a model of your own (bones model guide), \`${m.line}\` and its mesh in cast.Options { meshes }`
  return `${m.near ? 'nearest' : 'write'}${l ? ` in look ${l}` : m.near ? '' : ' in every look'}: \`${m.line}\``
}
const each = (word, looks, kinds) => {
  const all = new Map(); for (const k of looks) { const m = kinds.map(x => meant(word, k, x)).find(Boolean); if (m) { const id = m.near + m.line; all.set(id, [[...all.get(id)?.[0] ?? [], k], m]) } }
  return [...all.values()].map(([l, m]) => say(l, m)).join('; ')
}
/// Words for a complaint of the recipe reader about a part, a garment, a thing, a cut or a beard: the engine knows only its own names. `look` is the one of the recipe; without it all three are told.
export function advised(why, look) {
  const m = /nothing builds "(\w+)" in this look|no (part|garment|gear|cut|beard) called "([\w-]+)"|(?:garment|gear|cut|beard) "([\w-]+)" is made for look \w+ alone/.exec(why); if (!m) return why
  const said = each(m[1] ?? m[3] ?? m[4], look ? [look] : LOOKS, [/\b(cut|beard) (?:called )?"/.exec(m[0])?.[1]?.replace('cut', 'hair') ?? '']); if (!said) return why
  // The names the reader offers are near in letters only.
  return `${why.slice(0, m.index + m[0].length)}; ${said}`
}
/// A line for each of these words that a recipe has another name for.
export const told = (words, look) => words.split(/[\s,]+/).flatMap(w => { const l = each(w, look ? [look] : LOOKS, ['', 'hair', 'beard']); return l ? [`  ${w}: ${l}`] : [] })
/// The look a recipe names.
export const lookOf = text => /^\s*look\s+(facet|painted|real)\b/m.exec(text)?.[1]
/// Lines of a person that are well written, but that its look cannot build: [{ line, why }]. The recipe reader finds these only while it builds the figure.
export function unbuilt(text) {
  const look = lookOf(text); if (!look) return []
  return text.split('\n').flatMap((l, i) => { const w = /^\s*(\w+)/.exec(l)?.[1], e = w && ONE.has(w) && meant(w, look); return e && ONE.get(w).every(k => k !== look) ? [{ line: i + 1, why: advised(`"${l.trim()}": nothing builds "${w}" in this look`, look) }] : [] })
}
/// The parts that only some looks build. tools/agent/test/wear.test.mjs asks the engine for them.
export const ONE = new Map([['necklace', 'ring', 'dagger', 'targe', 'wraps', 'skin'].map(w => [w, ['painted']]), ['sash', 'bodice'].map(w => [w, ['facet', 'painted']]),
  ['bag', 'waistcoat', 'shawl', 'pinafore', 'surcoat', 'sleeves', 'hood', 'braid', 'gauntlets', 'apron', 'shield', 'quiver', 'bow', 'axe', 'hammer', 'staff', 'jerkin', 'shoulders', 'panels', 'bracers', 'harness', 'tabard', 'scar', 'skirt'].map(w => [w, ['facet']])].flat())
/// For a part that only some looks build: which, and what the others write.
export const elsewhere = w => { const of = ONE.get(w); return of ? ` Only in look ${of.join(' and ')}; ${each(w, LOOKS.filter(k => !of.includes(k)), [''])}` : '' }
