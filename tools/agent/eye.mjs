// Local, repeatable picture review, shared by the CLI and MCP.
import { mkdtempSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { game, output, rel } from './core.mjs'
import { load, save, sheet, shrink } from './png.mjs'
import { capture } from './eye-play.mjs'
import { limits, measure } from './eye-measure.mjs'
import { source } from './eye-scene.mjs'
import { judge } from './eye-judge.mjs'

const ask = ({ theme, faces }) => [
  'Which three things would a stranger call unfinished? Name a picture and a place for each.',
  'Where does the player disappear against the ground? Which pose reads as stiff?',
  theme ? `Which two details tie the ${theme} menu${faces.length ? ' and ' + faces.join(', ') + ' lettering' : ''} to this scene? What would make the ending belong here?`
    : 'Which words compete with the picture? What would you change to make the title and ending belong to this game?'
]

// Keep captions outside the picture. A score at top left is often the very
// thing that needs judging. The small sheet font has no question mark.
export function board(pics, names) {
  const padded = pics.map(({ w, h, px }) => ({ w, h: h + 20, px: Buffer.concat([Buffer.alloc(w * 20 * 4, 24), px]) }))
  const grid = sheet(padded, names)
  const prompts = ['1. Name three unfinished things and where they are.', '2. Find a stiff pose or a silhouette lost in the ground.', '3. Name a word that fights the picture. Redesign that line.']
  const w = Math.max(grid.w, 480), h = grid.h + 68, px = Buffer.alloc(w * h * 4, 24)
  for (let y = 0; y < grid.h; y++) grid.px.copy(px, y * w * 4, y * grid.w * 4, (y + 1) * grid.w * 4)
  const footer = sheet(prompts.map(() => ({ w, h: 16, px: Buffer.alloc(w * 16 * 4, 24) })), prompts, w, 1)
  footer.px.copy(px, (grid.h + 6) * w * 4)
  return { w, h, px }
}

export function review(tools) {
  const { GAME: game, WEB: web, SIZE: size, PLAY: play, ENV: env, OUT: out } = tools
  return {
    about: 'Plays a fresh game and reviews the pictures, worst first. Also bones look at GAME. See docs/EYE.md.',
    args: { game, web, size, play, env, out, won: { type: 'string', about: 'input that wins, as in --play' }, lost: { type: 'string', about: 'input that loses, as in --play' } },
    run: (ctx, args) => inspect(ctx, args, tools)
  }
}

async function inspect(ctx, a, tools) {
  const g = game(a.game), info = source(g)
  const custom = a.out && output(a.out, '.png')
  const dir = mkdtempSync(ctx.session.path('review', g + '-')), out = custom || join(dir, 'sheet.png')
  const data = join(dir, 'review.json'), frames = [], pics = []
  function keep(name, file, state, mask) {
    const im = load(file)
    frames.push({ name, file: rel(file), ...state, ...measure(im, mask) })
    pics.push(shrink(im, 480))
  }
  const { missing, errors } = await capture(ctx, a, info, dir, keep, tools)
  const findings = judge(info, frames), questions = ask(info)
  save(out, board(pics, frames.map(f => f.name)))
  const { theme, faces, intent, cover, terrain } = info
  writeFileSync(data, JSON.stringify({ game: g, web: !!a.web, theme, faces, intent, cover, terrain, limits, frames, findings, missing, errors, questions }, null, 2) + '\n')
  const text = [
    ...findings.map((f, i) => `${i + 1}. ${f.frame} — ${f.problem}. ${f.line ? f.line + ' ' : ''}${f.change}.`),
    ...findings.length ? [] : ['No measured fault crossed a limit. Judge the pictures below.'],
    `${frames.length} pictures in ${rel(out)} · measurements in ${rel(data)}`,
    ...missing.length ? ['Coverage — ' + missing.join(', ')] : [],
    ...questions,
    ...errors.map(e => 'PROBLEM ' + e)
  ].join('\n')
  return { ok: !findings.length && !errors.length, text, images: [out] }
}
