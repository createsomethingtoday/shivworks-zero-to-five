import { bones } from '../suite.mjs'
/// Every drawn look of library/styles, drawn once: a mistake in WGSL shows only when a card compiles it.
export default { run: ['node', 'tools/test/looks.mjs'], of: ['library/styles', 'show_styles', 'gfx', 'kit', 'style', 'tools/test/looks.mjs'], reads: [...bones, 'library/styles/', 'games/show_styles/', 'tools/test/looks.mjs', 'tools/agent/png.mjs'], guess: 60, card: true }
