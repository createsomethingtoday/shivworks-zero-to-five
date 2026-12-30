import { bones, node } from '../suite.mjs'
export default { run: node('shaders'), of: ['tools/agent/', 'tools/browser.mjs', 'tools/library-files.mjs', 'tools/wasm/held.mjs', 'library/'], reads: [...bones, 'engine/', 'library/', 'tools/library-files.mjs'], guess: 8, card: true }
