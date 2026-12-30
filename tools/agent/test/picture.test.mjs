// node --test tools/agent/test/picture.test.mjs: which pictures bones screenshot calls black or flat.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { suspicious } from '../png.mjs'

const picture = f => { const w = 160, h = 90, px = new Uint8Array(w * h * 4); for (let i = 0; i < w * h; i++) px.set([...f(i % w, i / w | 0), 255], i * 4); return { w, h, px } }
test('a picture in one bit is a picture; one colour, black, and a speck on one colour are not', () => {
  const on = [226, 222, 205], off = [30, 28, 38]
  assert.ok(!suspicious(picture((x, y) => (x >> 3) + (y >> 3) & 1 ? on : off))); assert.ok(!suspicious(picture((x, y) => x > 60 && x < 90 && y > 30 && y < 60 ? on : off)), 'a small figure on an empty page')
  assert.match(suspicious(picture(() => on)), /one flat colour/); assert.match(suspicious(picture((x, y) => x === 5 && y < 3 ? on : [90, 90, 120])), /one flat colour/); assert.match(suspicious(picture(() => [0, 0, 0])), /black/)
})
