// What a run says with `mistake:` belongs into the answer of the command that ran it, not only into a log: each once, with how often it came.
import { nearest } from './names.mjs'
import { advised } from './wear.mjs'

/// A list of more than twelve names is cut down to those nearest to the word that is not among them.
export const brief = why => why.replace(/^(.*?)(; there are|\.? Choices:) ((?:[^,;]+, ){12,}[^,;]+?)\.?$/, (all, said, lead, list) => {
  const word = /"([^"]+)"|'([^']+)'|called (\S+)$/.exec(said), l = list.split(', '), n = word ? nearest(word[1] ?? word[2] ?? word[3], l) : []; return `${said}; ${n.length ? `near it: ${n.join(', ')}` : `there are ${l.slice(0, 8).join(', ')} and ${l.length - 8} more`}`
})
/// Adds the mistakes of a log to `into`: { what is wrong: how often }. Of several runs the one counts that said it most often.
export function mistakes(log, into = new Map()) {
  const now = new Map(); for (const m of log.matchAll(/^(?:.*?[ \t])?mistake: (.*)$/gm)) { const t = m[1].trim(); now.set(t, (now.get(t) ?? 0) + 1) }
  for (const [t, n] of now) into.set(t, Math.max(n, into.get(t) ?? 0)); return into
}
/// One line for each. Only the first 40: more come from one cause.
export const told = all => { const l = [...all].map(([t, n]) => `mistake: ${brief(advised(t))}${n > 1 ? ` (${n} times)` : ''}`); return l.length > 40 ? [...l.slice(0, 40), `and ${l.length - 40} more mistakes`] : l }
/// The same out of lines that `told` made for several runs, among others that stay in front as they are.
export function gathered(lines) {
  const all = new Map(), rest = []; for (const l of new Set(lines)) { const m = typeof l === 'string' && /^mistake: (.*?)(?: \((\d+) times\))?$/.exec(l); if (m) all.set(m[1], Math.max(+(m[2] ?? 1), all.get(m[1]) ?? 0)); else rest.push(l) }
  return [...rest, ...told(all)]
}
/// The end of an answer: every mistake on a line of its own.
export const problems = all => told(all).map(l => '\nPROBLEM ' + l).join('')
