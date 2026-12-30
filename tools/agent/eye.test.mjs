// node --test tools/agent/eye.test.mjs
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { measure } from './eye-measure.mjs'
import { describe, near } from './eye-scene.mjs'
import { judge } from './eye-judge.mjs'
import { portrait, walk, outcome, reported } from './eye-play.mjs'
import { checked } from './ops.mjs'

const w = 240, h = 140
function frame(draw, name = 'play') {
  const px = Buffer.alloc(w * h * 4, 255), ids = new Uint32Array(w * h)
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const [value, id] = draw(x, y), p = y * w + x
    px.fill(value, p * 4, p * 4 + 3)
    ids[p] = id
  }
  const mask = { ids, classes: new Map([[2, 'ground'], [256, 'figure']]), player: 256 }
  return { name, ...measure({ px, w, h }, mask) }
}
const info = { intent: [], rows: [], terrain: 'level.scene:4', camera: 'orbit distance 12', faces: [], sun: 'level.scene:2' }
const rules = (f, change = {}) => judge({ ...info, ...change }, [f]).map(i => i.rule)
test('flat ground, not open sky, roads or a small patch at the edge', () => {
  const ground = frame((x, y) => [120, y > 64 ? 2 : 0])
  assert.deepEqual(rules(ground), ['bare'])
  assert.deepEqual(rules(ground, { cover: 'forest' }), [])
  assert.deepEqual(rules(frame((x, y) => [120, y > 120 ? 2 : 9])), [])
  // Fine grit alone still reads as a single flat expanse.
  assert.deepEqual(rules(frame((x, y) => [120 + (x * y % 42), 2])), ['bare'])
  assert.deepEqual(rules(frame((x, y) => [80 + 60 * (Math.floor(x / 5) % 2), 2])), [])
  assert.deepEqual(rules(frame(() => [120, 0])), [])
})
test('the player is measured only from object numbers, against its own boundary', () => {
  const figure = (x0, size, ink) => frame((x, y) => x >= x0 && x < x0 + 4 && y > 40 && y <= 40 + size ? [ink, 256] : [100, 0])
  assert.deepEqual(rules(figure(10, 6, 250)), ['height'])
  assert.deepEqual(rules(figure(10, 16, 105)), ['contrast'])
  assert.deepEqual(rules(figure(0, 40, 225)), ['cut'])
  assert.deepEqual(figure(0, 40, 225).edgeObjects, [{ id: 256, kind: 'figure', sides: ['left'] }])
  assert.deepEqual(rules(figure(100, 40, 225)), [])
  assert.deepEqual(rules(figure(10, 6, 250), { camera: 'top' }), [])
})
test('sharp repeated dark edges in ground differ from a slope and from flat sky', () => {
  const sharp = frame(x => [x % 12 < 6 ? 120 : 25, 2])
  assert.deepEqual(rules(sharp), ['shadows'])
  assert.deepEqual(rules(frame(x => [x, 2]), { cover: 'grass' }), [])
  assert.deepEqual(rules(frame(x => [x % 12 < 6 ? 120 : 25, 0])), [])
})
test('intent and lighting studies leave layout failures visible', () => {
  const black = { ...frame(() => [12, 0]), menu: 'title' }
  assert.deepEqual(rules(black), ['black', 'empty'])
  assert.deepEqual(rules(black, { intent: ['dark'] }), [])
  assert.deepEqual(rules({ ...black, menu: 'play', name: 'night study' }), [])
  assert.deepEqual(rules({ ...black, problems: ['text "Play" and button "Go" overlap by 12x8'] }, { intent: ['dark'] }), ['overlap'])
  assert.deepEqual(rules(frame(() => [100, 2]), { intent: ['plain'] }), [])
  assert.deepEqual(rules(frame(() => [251, 0])), ['white'])
  const room = frame((x, y) => [x > 70 && x < 170 && y > 40 && y < 100 ? 110 : 12, 0])
  assert.deepEqual(rules(room), [])
})
test('five distinct faults at most, direct UI evidence first, strongest example kept', () => {
  const f = { ...frame(() => [0, 2]), problems: ['text "x" at 12,3 44x10 leaves the 40x30 screen', 'text "x" and text "y" overlap by 8x8', 'text "y": grey is 1.1:1, needs 3'] }
  const out = judge(info, [{ ...f, name: 'first', black: 0.7 }, f, { ...f, name: 'end', menu: 'over' }])
  assert.deepEqual(out.map(i => i.rule), ['overlap', 'cut', 'words', 'black', 'bare'])
  assert.equal(out[3].frame, 'play')
  assert.equal(out[4].line, info.terrain)
})
test('named faces, positions, theme and cover come from the game', () => {
  const code = 'kit.KitDesc { theme: "Lagoon", letters: "paper" }\nu.canvas.face("paper")\nu.canvas.face("block")'
  const rows = ['entity tree at=25,0,0', 'model file=fir.txt', 'entity stone at=31,0,0', 'model file=stone.txt', 'cover forest'].map((text, i) => ({ at: 'x.scene:' + i, text }))
  const d = describe(rows, [], code)
  assert.deepEqual(d.faces, ['paper', 'block'])
  assert.equal(d.theme, 'Lagoon')
  assert.equal(d.styled, false)
  assert.equal(describe([], [], 'kit.KitDesc { style: "" }').styled, false)
  assert.equal(describe([], [], 'kit.KitDesc { style: looks[0] }').styled, true)
  assert.equal(d.cover, 'forest')
  assert.deepEqual(near(d, { player: [0, 0, 0, 0], markers: { item_1: [3, 0, 1], item_2: [4, 0, 0] } }), ['fir.txt', 'item'])
})
test('review keeps live look, uses declared keys and distinguishes a specimen from a real round', () => {
  assert.deepEqual(checked('look', { game: 'at' }), { game: 'at' })
  assert.equal(checked('review', { game: 'demo', web: true }).web, true)
  assert.equal(walk({ controls: { forward: 11 } }).events[0].code, 11)
  assert.equal(portrait({ player: [1, 2, 3, 0] }, { camera: 'first' }), undefined)
  assert.equal(outcome({ notes: { menu: 'over' } }), undefined)
  assert.equal(outcome({ notes: { 'last round': '1: Victory, 3 stars' } }), 'won')
  assert.equal(outcome({ notes: { 'last round': '1: Time up, lost' } }), 'lost')
  assert.equal(outcome({ notes: { 'last round': '1: Runner-up, 1 stars' }, goals: { win: false } }), 'lost')
})

test('captions and questions leave the original top-left score visible', async () => {
  const { board } = await import('./eye.mjs')
  const px = Buffer.alloc(w * h * 4, 233), out = board([{ px, w, h }], ['play'])
  assert.equal(out.px[20 * out.w * 4], 233)
  assert.ok(out.h > h + 20)
  assert.ok(out.px.subarray((h + 20) * out.w * 4).includes(240))
})
test('unknown measurements stay unknown, and a missing object archive is refused', async () => {
  const { layers } = await import('./eye-layers.mjs')
  const m = measure({ w, h, px: Buffer.alloc(w * h * 4, 128) })
  for (const k of ['hero', 'ground', 'strokeContrast', 'skyOrBackground', 'edgeObjects']) assert.equal(m[k], null)
  assert.throws(() => layers(Buffer.alloc(512), w * h, 256), /no matching object numbers/)
})
test('thin lettering over a recorded background has a measured contrast', () => {
  const base = Buffer.alloc(w * h * 4, 24), px = Buffer.from(base)
  for (let y = 10; y < 80; y++) for (let x = 20; x < 84; x += 8) px.fill(245, (y * w + x) * 4, (y * w + x + 2) * 4)
  const mask = { ids: new Uint32Array(w * h), classes: new Map(), player: 0, backdrop: { px: base, w, h } }
  assert.ok(measure({ w, h, px }, mask).strokeContrast > 10)
  assert.equal(measure({ w, h, px: base }, mask).strokeContrast, null)
})
test('never prescribe a different sun for lamp shadows, or ignore a blocked camera', () => {
  const sharp = frame(x => [x % 12 < 6 ? 120 : 25, 2])
  assert.deepEqual(rules({ ...sharp, varied: { sun: -16 } }), [])
  assert.deepEqual(rules({ ...sharp, name: 'night study' }), [])
  const faults = [['hidden', 180, 3]]
  assert.deepEqual(rules({ ...sharp, varied: { sun: -16 }, camera: { faults } }), ['hidden'])
})

test('the play HUD does not belong to the title, and a fix points to the second area', () => {
  const ui = 'text "Mill" and text "Gate" overlap by 14x9'
  assert.deepEqual(reported(ui, ui), [])
  assert.deepEqual(reported(ui), [ui])
  const rows = ['title: "Mill Gate"', 'u.open("a", ui.Area {})', 'u.text("Mill")', 'u.open("b", ui.Area {})', 'u.text("Gate")'].map((text, at) => ({ text, at: 'hud.blood:' + (at + 1) }))
  const [fault] = judge({ ...info, rows }, [{ name: 'play', problems: [ui] }])
  assert.equal(fault.line, 'hud.blood:4')
  const steps = walk({ controls: { right: 7 } })
  assert.ok(steps.events.some(e => e.t > 180 && e.code === 7))
})

test('a runtime mistake leaves pictures and a sticky HUD warning belongs to play', async () => {
  const { games, hasAgent } = await import('./core.mjs')
  const { capture } = await import('./eye-play.mjs')
  const ui = 'text "A" and text "B" overlap by 4x4'
  const frames = [], state = { commands: { 'menu title': true, 'menu play': true }, notes: { interface: ui } }
  const link = { ask: async () => state, play: async () => state }
  const tools = { sized: () => '320x180', target: () => ({}), session: (c, g, b, f) => f(link), complaints: () => ['missing sound'] }
  const got = await capture({}, { game: games().find(hasAgent), web: true }, {}, '.', (name, path, s) => frames.push([name, s.problems]), tools)
  assert.deepEqual(got.errors, ['missing sound'])
  assert.deepEqual(frames, [['title', []], ['first steps', [ui]], ['play', []]])
})
