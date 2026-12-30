import { bones, node } from '../suite.mjs'
export default { run: node('bake'), of: ['tools/bake.sh', 'studio', 'games/studio/', 'games/model_demo/', 'engine/model/', 'engine/kept/', 'engine/kit/', 'games/start_side/assets/', 'games/start_first/assets/'], reads: [...bones, 'studio'], guess: 15 }
