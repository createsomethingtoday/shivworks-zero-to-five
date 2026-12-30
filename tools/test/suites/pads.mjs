import { web } from '../suite.mjs'
/// Gamepads in a browser, played by a script: signs, shakes, and a device nobody knows, set up on its own page.
export default { run: ['sh', '-c', 'BONES_THREADS=0 tools/build-web.sh ui_demo && exec node tools/test/pads.mjs'], of: ['ui', 'input', 'engine/rhi/web', 'ui_demo', 'tools/browser.mjs', 'tools/test/pads.mjs'], reads: [...web, 'ui_demo', '*package.blood', 'tools/linker.sh'], guess: 40, card: true }
