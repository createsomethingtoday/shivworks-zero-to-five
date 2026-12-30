// node tools/test/far_sides.mjs: no mesh that comes with Bones, nor a level of one, is drawn without the far sides of its triangles where one of these can be seen.
import { spawnSync } from 'node:child_process'
import { readdirSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
const root = join(dirname(fileURLToPath(import.meta.url)), '../..'), list = d => { try { return readdirSync(join(root, d)).filter(f => f.endsWith('.txt')).map(f => `${d}/${f}`) } catch { return [] } }
const run = (...a) => { const r = spawnSync(a[0], a.slice(1), { cwd: root, encoding: 'utf8', maxBuffer: 1 << 28 }); return { code: r.status, text: (r.stdout ?? '') + (r.stderr ?? '') + (r.error ?? '') } }
const built = run('tools/blood', 'build', 'far_sides.main', '--release', '-o', 'build/far_sides'); if (built.code !== 0) { console.log(built.text); process.exit(1) }
const files = [...list('library/models'), ...readdirSync(join(root, 'games')).flatMap(g => list(`games/${g}/assets`))], own = ['shapes', 'vehicles', 'figures', 'creatures', ...files]
let bad = false
for (const [what, least, ...a] of [['meshes', 1000, '--rays', 2000, ...own], ['their levels', 3000, '--levels', '--rays', 2000, ...own], ['meshes, settled beforehand', 1000, '--baked', '--rays', 2000, ...own], ['their levels where the processor draws', 500, '--rough', '--rays', 2000, ...own], ['houses, plans and dungeons', 10000, '--rays', 300, 'houses']]) {
  const r = run('build/far_sides', ...a.map(String)), told = r.text.match(/(\d+) meshes, (\d+) drawn without far sides, \d+ of them wrongly/), ok = r.code === 0 && told && +told[2] >= least; bad ||= !ok
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${what}: ${told?.[0] ?? 'no answer'}`); if (!ok) console.log(r.text.split('\n').filter(l => !/^(kept|left out)/.test(l)).join('\n'), told && +told[2] < least ? `at least ${least} should be: was all of it found?` : '')
}
process.exit(bad ? 1 : 0)
