// Read only the game and the scene it actually names. Source hints are declarations,
// never a substitute for an object mask or for the UI's own report.
import { readFileSync, readdirSync } from 'node:fs'
import { join } from 'node:path'
import { ROOT, inside, rel } from './core.mjs'

export function source(game) {
  const dir = join(ROOT, 'games', game), rows = [], intent = new Set()
  function add(path) {
    const f = inside(path, dir), file = rel(f)
    for (const [i, line] of readFileSync(f, 'utf8').split(/\r?\n/).entries()) {
      const ask = /^\s*\/\/\s*bones review:\s*((?:(?:dark|plain)\s*)+)$/i.exec(line)
      if (ask) for (const word of ask[1].toLowerCase().split(/\s+/)) intent.add(word)
      const text = line.trim()
      if (text && !text.startsWith('//')) rows.push({ at: file + ':' + (i + 1), text })
    }
  }
  for (const f of readdirSync(dir).filter(x => x.endsWith('.blood') && !/(_tests|package)\.blood$/.test(x)).sort()) add(join(dir, f))
  const code = rows.map(r => r.text).join('\n')
  const opened = new Set([...code.matchAll(/\bLevel\.open(?:_with)?\([^,]+,\s*"([\w/-]+)"/g)].map(m => m[1]))
  const files = readdirSync(dir, { recursive: true }).filter(f => f.endsWith('.scene') && opened.has(f.slice(7, -6).replaceAll('\\', '/')))
  if (files.length === 1) add(join(dir, files[0]))
  return describe(rows, [...intent], code)
}

export function describe(rows, intent, code) {
  const find = re => rows.find(r => re.test(r.text))?.at
  const desc = /\bKitDesc\s*\{([\s\S]*?)\}/.exec(code)?.[1]
  const field = key => new RegExp('\\b' + key + '\\s*:\\s*"([^"]*)"').exec(desc)?.[1]
  const faces = new Set([field('letters'), ...[...code.matchAll(/\.(?:wear|face)\("([^"]+)"\)|\bfont:\s*ui\.(\w+)/g)].map(m => m[1] ?? m[2])].filter(Boolean))
  const scene = rows.filter(r => r.at.includes('.scene:')), things = []
  let pos, terrain, cover, sun, sunHeight, kind
  for (const { text, at } of scene) {
    const [what, word] = text.split(/\s+/), attr = key => new RegExp('(?:^|\\s)' + key + '=([^\\s]+)').exec(text)?.[1]
    if (what === 'entity') {
      pos = attr('at')?.split(',').map(Number)
      if (/\btags=\S*\b(stock|plan)\b/.test(text)) pos = null
    }
    if (what === 'terrain') { terrain = at; kind = attr('color') }
    if (what === 'material' && attr('say')) kind = attr('say')
    if (what === 'cover') cover = word
    if (what === 'sun') { sun = at; sunHeight = Number(attr('height')) }
    if (pos?.length === 3 && /^(model|building|npc|tree|plant|light|shape|pickup|prop|water|rock|mesh)$/.test(what))
      things.push({ pos, kind: attr('file') ?? attr('kind') ?? attr('who') ?? what })
  }
  return { intent, rows, things, terrain, kind, cover, sun, sunHeight, kit: find(/\bKitDesc\s*\{/), camera: field('camera'), theme: field('theme') || (desc ? 'Midnight' : undefined), faces: [...faces],
    styled: /\bstyle\s*:\s*(?=[^\s"]|"[^"])/.test(desc ?? '') || /\.draw_as\(/.test(code),
    flat: /\.quality\.flat\(\)/.test(code), varies: /\.variant\(\)/.test(code), hour: /\.vary\("hour"/.test(code),
    seed: /env\("SEED"\)/.test(code), sky: !!desc && !/\bsky:\s*false/.test(desc), pilot: /env\("PILOT"\)/.test(code), ending: /\.(over|ended)\(\s*[^)\s]/.test(code) }
}

export function near(info, s) {
  const kinds = new Set(), p = s.player
  if (!p || !p.every(Number.isFinite)) return null
  function take([x, y, z], kind) {
    if (Math.hypot(x - p[0], y - p[1], z - p[2]) <= 30) kinds.add(kind)
  }
  for (const t of info.things) take(t.pos, t.kind)
  for (const [name, m] of Object.entries(s.markers ?? {})) take(m, m[3] || name.replace(/[_ -]?\d+$/, ''))
  return [...kinds].sort()
}
