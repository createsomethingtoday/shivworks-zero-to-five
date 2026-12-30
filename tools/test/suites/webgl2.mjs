import { web } from '../suite.mjs'
/// Every shader the engine makes in a browser without WebGPU, turned into GLSL: no browser, no graphics card. `webgl` plays the games that way, by name only.
export default { run: ['node', 'tools/test/webgl2.mjs'], of: ['engine/', 'library/styles', 'webgl2_lab', 'tools/test/webgl2.mjs'], reads: [...web, 'engine/', 'library/styles/', 'webgl2_lab', '*package.blood', 'tools/linker.sh', 'tools/test/webgl2.mjs'], guess: 45 }
