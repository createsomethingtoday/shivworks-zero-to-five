import { node, whole } from '../suite.mjs'
// One collection of a small game takes another art style, and no other file of it may change by a byte.
// And every look for running games: settings that exist, bounds, names that clash with nobody's.
export default { run: node('style', 'tools/agent/test/looks.test.mjs'), of: ['tools/agent', 'games/style_tool', 'games/sprite_tool', 'games/studio', 'games/model_demo', 'library/styles'], reads: whole, guess: 40 }
