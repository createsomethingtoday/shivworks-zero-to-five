// The agent's native recorder knows what was drawn under the interface. Read its single
// frame in memory. No external archive tools, extraction, or files named by the archive.
import { readFileSync, rmSync } from 'node:fs'
import { join } from 'node:path'
import { inflateRawSync } from 'node:zlib'
import { decode } from './png.mjs'
import { Refusal } from './core.mjs'

export function layers(tar, pixels, player) {
  let objects, ids, backdrop
  for (let p = 0; p + 512 <= tar.length && tar[p];) {
    const name = tar.toString('ascii', p, p + 100).split('\0')[0]
    const n = parseInt(tar.toString('ascii', p + 124, p + 135), 8)
    if (!(n >= 0 && p + 512 + n <= tar.length)) break
    const file = tar.subarray(p + 512, p + 512 + n)
    p += 512 + Math.ceil(n / 512) * 512
    if (name.endsWith('.objects.json')) objects = JSON.parse(file.toString())
    if (name.endsWith('.rgb.png')) backdrop = decode(file)
    if (!name.endsWith('.labels.npz')) continue
    // engine/episode/files.blood writes NPY 1.0 in deflated zip entries with sizes in the local header.
    for (let i = 0; i + 30 <= file.length && file.readUInt32LE(i) === 0x04034b50;) {
      const len = file.readUInt16LE(i + 26), at = i + 30 + len + file.readUInt16LE(i + 28), end = at + file.readUInt32LE(i + 18)
      if (file.toString('ascii', i + 30, i + 30 + len) === 'ids.npy') {
        const b = inflateRawSync(file.subarray(at, end), { maxOutputLength: pixels * 4 + 1024 })
        const raw = b.subarray(10 + b.readUInt16LE(8))
        if (raw.length === pixels * 4) ids = new Uint32Array(raw.buffer.slice(raw.byteOffset, raw.byteOffset + raw.length))
      }
      i = end
    }
  }
  if (!ids || !Array.isArray(objects)) throw new Refusal('the recording has no matching object numbers')
  const classes = new Map()
  for (const o of objects) {
    if ((o.count ?? 1) > 1000000) throw new Refusal('too many recorded objects')
    for (let j = 0; j < (o.count ?? 1); j++) classes.set(o.id + j, o.class)
  }
  return { ids, classes, backdrop, player: ['figure', 'vehicle'].includes(classes.get(player)) ? player : 0 }
}

export async function labels(link, state) {
  if (!state.layers?.includes('ids') || state.done || state.shared) return
  const [w, h] = state.size, base = join(link.r.dir, 'eye')
  // The clock is paused. Record the same view without the UI, after the normal shot.
  try {
    await link.ask(`watch rgb,ids,depth ${w}x${h} 60 ${base}`)
    const r = await link.ask('watch off')
    return layers(readFileSync(base + '.tar'), w * h, r.player_id)
  } finally { rmSync(base + '.tar', { force: true }) }
}
