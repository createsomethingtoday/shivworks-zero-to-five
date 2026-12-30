// Games that a test makes in games/ and takes away again. Each run has names of its own, so that two runs at once leave each other's games alone.
import { readdirSync, rmSync } from 'node:fs'
import { join } from 'node:path'
import { ROOT } from '../core.mjs'

/// `test_empty_race_4711`: .gitignore knows the shape by the number at the end.
export const scratch = (what, pid = process.pid) => `test_empty_${what ? what + '_' : ''}${pid}`
const running = pid => { try { process.kill(pid, 0); return true } catch (e) { return e.code !== 'ESRCH' } }
/// Takes away what this run made, and what a run that is no more has left.
export function sweep(dir = join(ROOT, 'games')) {
  for (const n of readdirSync(dir)) {
    const pid = +(/^test_empty_(?:[a-z]+_)?(\d+)$/.exec(n)?.[1] ?? 0)
    if (pid && (pid === process.pid || !running(pid))) rmSync(join(dir, n), { recursive: true, force: true })
  }
}
