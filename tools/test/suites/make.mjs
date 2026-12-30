import { node, played, whole } from '../suite.mjs'
export default { run: node('make', 'tools/agent/test/recipes.test.mjs', 'tools/agent/test/habits.test.mjs', 'tools/agent/test/scale.test.mjs', 'tools/agent/test/wear.test.mjs'), of: [...played, 'games/studio', 'games/model_demo', 'games/character'], reads: whole, guess: 40, card: true }
