import { bones, node, played } from '../suite.mjs'
/// What a machine without a screen and a graphics card can do.
export default { run: node('bare'), of: [...played, 'terrain_demo', 'town_demo', 'show_endless', 'engine/gfx/pages', 'engine/gfx/levels', 'hotload', 'tools/dev.sh', 'tools/play.sh'], reads: [...bones, 'agent_demo'], guess: 60 }
