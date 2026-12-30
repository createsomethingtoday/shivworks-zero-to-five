import { web } from '../suite.mjs'
/// A game that moves, in a browser that has WebGPU and no graphics card for it: `webgl-starters` asks for WebGL2 in the address, and then host.js takes another way.
export default { run: ['node', 'tools/test/webgl-starters.mjs', 'start_top', '--ways=unasked'], of: ['engine/plat', 'engine/rhi', 'tools/browser.mjs', 'tools/test/webgl-starters.mjs'], reads: [...web, 'start_top', '*package.blood', 'tools/linker.sh', 'tools/agent/png.mjs', 'tools/test/webgl-starters.mjs'], guess: 60 }
