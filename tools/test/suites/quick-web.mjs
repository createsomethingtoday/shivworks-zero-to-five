import { bones } from '../suite.mjs'
export default {
  run: ['node', '--test', 'tools/wasm/quick.test.mjs'],
  of: ['tools/agent/', 'tools/browser.mjs', 'tools/bones', 'tools/build-web.sh', 'tools/wasm/'],
  reads: [...bones, 'tools/windows.mjs', 'tools/linker.sh', 'library/styles/'],
  guess: 8, card: true
}
