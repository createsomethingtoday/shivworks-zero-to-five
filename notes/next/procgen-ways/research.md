# Ways to generate: what others know

Read on 26 December 2026. **Read** means the page or paper was opened; **seen** means only a search result or its abstract was; **known** means general knowledge with the paper's data checked at Crossref, not read again for this. Ideas are free. Code may be read closely, or taken with its notice, only where the licence below is MIT, BSD, Apache-2.0, ISC, zlib or public domain.

## 1. The methods

"Proof": can a level made this way be shown to be playable? **By making** = every result is right by the way it is built; **by looking** = a check afterwards, and another try; **no** = nothing to check against.

| Method | Good for | Bad for | Cost | Proof | Sources; code with a free licence |
| --- | --- | --- | --- | --- | --- |
| **Noise and fields** (Perlin, Worley, ridges, warped) | hills, biomes, ore, wear; any place asked alone, in any order | intent: it does not know whether a cave is joined to anything, or a cliff can be climbed | ns a sample; no memory | no; by looking | read: [runevision, planning at scale](https://runevision.github.io/LayerProcGen/md_PlanningAtScale.html). FastNoiseLite (MIT), OpenSimplex2 (CC0) |
| **Several fields crossed** (height, rain, warmth, drainage) | biomes that make sense | exact wishes | as noise | no | read: [T. Adams, Game AI Pro 2, ch. 41](http://www.gameaipro.com/GameAIPro2/GameAIPro2_Chapter41_Simulation_Principles_from_Dwarf_Fortress.pdf) (2015): fields kept apart gave better biomes than one fractal; rain shadow and drainage were what helped most |
| **Erosion by simulation** (stream power, drops, talus) | valleys that belong together, rivers that arrive | endless worlds: water needs the whole map | seconds for 1024 x 1024 (ours: 3 s in wasm) | rivers reach the sea by making | has Bones (`terrain`). known: Schott 2023, [doi](https://doi.org/10.1145/3592787). terrain-erosion-3-ways (MIT) |
| **Erosion as a filter** (a noise that follows the slope) | gullies on any height function, in pieces, on the graphics card too | true drainage: gullies need not end in a river | a few noises a sample | no | read: [runevision, March 2026](https://blog.runevision.com/2026/03/). Its code is said to be MPL-2.0 (seen, not checked): **idea only** |
| **Poisson and blue-noise placing** | trees, foes, loot: even, never touching | rows, groups, meaning | O(n) | distances by making | known: Bridson 2007, [doi](https://doi.org/10.1145/1278780.1278807). `foliage` has the parallel form (Wei 2008) |
| **Cellular automata** | caves, puddles, ragged edges | joined floors: needs a flood fill and a cut; far-reaching goals | O(cells x rounds) | by looking | known: Johnson et al. 2010, [doi](https://doi.org/10.1145/1814256.1814266), endless caves in pieces. seen: [arXiv 2609.06102](https://arxiv.org/abs/2609.06102) (2026): some problems have **no** solution with purely local rules, and global functions shorten the search |
| **Cutting up space (BSP), rooms and mazes** | offices, crypts, houses | natural places; every BSP map looks like one | O(n log n) | joined by making | read: [B. Nystrom 2014](https://journal.stuffwithstuff.com/2014/12/21/rooms-and-mazes/). libtcod, rot.js (BSD-3) |
| **A plan first: graph of rooms, locks and keys** | pace, detours, secrets, "where next?" | shape: a graph must still be laid onto a map, and may not fit | small; laying out by trying is the dear part | **keys before doors by making** | known: Dormans 2010, [doi](https://doi.org/10.1145/1814256.1814257). read: [Unexplored](https://www.boristhebrave.com/2021/04/10/dungeon-generation-in-unexplored/). Edgar (MIT) lays given graphs with hand-made rooms; its README advises fewer than 30 rooms |
| **Graph and shape grammars** | façades, fences, streets; growing plans step by step | whoever must read 200 rules; order matters | small | what the rules keep | known: Müller et al. 2006, [doi](https://doi.org/10.1145/1179352.1141931). read: [graph rewriting](https://www.boristhebrave.com/2021/04/02/graph-rewriting/): well understood, rarely used in games |
| **Rewriting pictures of cells** ("replace RBB by GGR") | mazes, caves, rivers, wear, small set pieces, all by one tiny rule language | large forms, unless combined with paths and plans | steps x cells | what the rules keep | read: [MarkovJunior](https://github.com/mxgmn/MarkovJunior) (MIT): a maze in one line, any number of dimensions |
| **Wave function collapse, model synthesis** | choosing tiles that fit when there are many (Townscaper, over 300 in Bad North) | see below | cells x tiles; grows with the area, fails more often the larger | local fit by making; the rest by looking | see below. WaveFunctionCollapse (MIT), DeBroglie (MIT), MarkovJunior (MIT) |
| **Pieces in a pattern** (Wang, herringbone) | endless maps from drawn pieces, in any order, no solver | a goal to reach | almost nothing | local fit by making | read: [Herringbone Wang tiles](http://nothings.org/gamedev/herringbone/) (Barrett 2011/2014), stb (public domain or MIT) |
| **Pieces grown from sockets** (jigsaw) | villages, forts: a start piece, then what fits its joints | loops: it grows trees; it ends where nothing fits | small | joined by making | read: [Minecraft wiki](https://minecraft.wiki/w/Jigsaw_structure) |
| **Marching cubes, surface nets, dual contouring** | caves and overhangs as a mesh; dual contouring keeps sharp edges | not a generator: it draws what a field says | per cell | no | known: Ju et al. 2002, [doi](https://doi.org/10.1145/566570.566586). godot_voxel (MIT). Bones has surface nets for rocks |
| **L-systems, space colonisation** | plants, roots, veins, cave networks | levels | small | no | read (abstract): [Runions et al. 2007](https://algorithmicbotany.org/papers/colonization.egwnp2007.html). `foliage` grows its plants already |
| **Answer sets and other solvers** (ASP, SAT) | puzzles and levels that **must** hold a list of facts; says "impossible" for sure | large maps; time that nobody can foretell; a solver in the browser | from ms to never | **by making**, all at once | known: Smith and Mateas 2011, [doi](https://doi.org/10.1109/tciaig.2011.2158545); Cooper 2022, [doi](https://doi.org/10.1609/aiide.v18i1.21944). clingo (MIT), Sturgeon (MIT) |
| **Search with a critic** (make many, keep the best; evolve) | things that are easy to judge and hard to build: difficulty, balance, variety | speed; a critic that can be fooled | n times the generator and the critic | as good as the critic | known: Togelius et al. 2011, [doi](https://doi.org/10.1109/tciaig.2011.2148116) |
| **Learned generators** (PCGML, GANs, language models that write levels) | style from many examples | few examples, rights in them, size, same bits everywhere | a model at run time | by looking: 88.4 % of MarioGPT's 250 levels could be finished by a searching player (abstract, [arXiv 2302.05981](https://arxiv.org/abs/2302.05981), 2023) | not for a small game that must give the same bits |
| **Language models as authors of rules** | the generator itself, its texts, its pieces | judging what is fun, without a check | once, before the game ships | whatever the engine checks | section 3 |

### Wave function collapse: weaknesses, and what people do about them
| Weakness | What helps | Source |
| --- | --- | --- |
| It comes to a stop (a place where nothing fits), more often in larger maps | try again from a saved start; go back a few choices; small blocks that overlap; tiles that may always end | read: Gumin's README (deciding it is NP-hard, "in practice surprisingly rarely"); [modifying in blocks](https://www.boristhebrave.com/2021/11/08/infinite-modifying-in-blocks/) (2021) |
| Everything looks alike: it uses all tiles everywhere | choose a few tiles for each level or area **before** it runs. Bad North bans cliffs on some islands; Caves of Qud cuts the map into areas with rules of their own | read: [tips and tricks](https://www.boristhebrave.com/2020/02/08/wave-function-collapse-tips-and-tricks/) (2020) |
| No large plan: a big map is the same soup | "driven": another method decides large forms, WFC only picks tiles | read: [driven WFC](https://www.boristhebrave.com/2021/06/06/driven-wavefunctioncollapse/) (2021): this is how Townscaper works |
| Parts are not joined | a path constraint over the whole map; dearer, and usually needs going back | read: [DeBroglie](https://boristhebrave.github.io/DeBroglie/articles/path_constraints.html) |
| Long thin things (walls, pipes, rivers) go wrong | lay them first with a path, then let it fill | read: O. Stålberg in [How Townscaper works](https://www.gamedeveloper.com/game-platforms/how-townscaper-works-a-story-four-games-in-the-making): "pretty bad for long, thin things"; Bad North still has islands that fail and are tried again |
| Endless maps depend on the way one walked | a fixed pattern of overlapping blocks in four layers: 12 earlier blocks for each final one, whatever the order | read: modifying in blocks |

So: a good **last** step, a poor first one. It is itself a greedy search that never goes back (seen: Karth and Smith 2017, [doi](https://doi.org/10.1145/3102071.3110566)).

### Endless, planned and always the same
The usual opinion, that worlds in chunks cannot look at their surroundings, is wrong (read: [LayerProcGen](https://runevision.github.io/LayerProcGen/), R. S. Johansen, talk 2024; MPL-2.0, **idea only**). Make the world in layers. A chunk of a layer reads only the layers below it, with a margin that is known beforehand. So roads can be planned over kilometres and still come out the same from every side. What crosses a border belongs to exactly one chunk. Example in its pages: places → which are joined → coarse heights → roads by path finding → fine land flattened under them.

## 2. Games known for it
| Game | How | What to learn |
| --- | --- | --- |
| **Spelunky** | 16 rooms in 4 x 4; a path walks down through them and says which sides must be open; 8 to 16 drawings for each kind of room, with chances inside; the rest filled with rooms that promise nothing | read: [D. Kazemi](https://tinysubversions.com/spelunkyGen/). **Path first, then pieces.** Playable by making; 16 cells are enough |
| **Dead Cells** | the world is fixed; each biome has a graph by hand (length, special rooms, how much of a maze); rooms are drawn by hand; the program tries rooms until entrances and roles fit; foes by length of fighting ground | read: [S. Bénard](https://deepnight.net/tutorial/the-level-design-of-dead-cells-a-hybrid-approach/): the program is held back as far as possible |
| **Hades** | rooms drawn by hand; foes and the reward behind each door change, and one sees the reward before choosing | read: [Kotaku, Oct 2020](https://kotaku.com/hades-level-design-is-less-random-than-it-seems-1845254545). **Choices vary more than walls do** |
| **Unexplored** | a circle through start and goal, one of 24 kinds of cycle, then smaller ones; locks, keys and obstacles stay abstract until late; themes decide what each step may use; about 5000 rules in all | read: [Boris 2021](https://www.boristhebrave.com/2021/04/10/dungeon-generation-in-unexplored/). **Two ways to the goal**, and big words first. The plan stays with the game: "pray for help" finds what blocks the player |
| **Noita** | herringbone tiles, chances inside each | read: [80.lv](https://80.lv/articles/noita-a-game-based-on-falling-sand-simulation/): the pattern hides the seams |
| **Diablo (1996)** | floor plan first, tiles after; four programs for four places; small patterns that repair; pieces for quests; not joined? thrown away and made again | read: [Boris 2019](https://www.boristhebrave.com/2019/07/14/dungeon-generation-in-diablo-1/) |
| **Caves of Qud** | several passes, WFC only inside areas laid out before; ruins of cultures from a made history | seen: [GDC 2019](https://gdcvault.com/play/1025913), read second-hand |
| **Bad North** | WFC with 300 tiles in 3D; each tile knows where one can walk; what nobody can reach becomes forest | read: Townscaper article above. **The unreachable is shown as such** |
| **Townscaper** | the player says solid or not, WFC dresses it; a grid of bent squares hides the grid | same |
| **Minecraft** | functions of the place: far noises (continents, erosion, ridges) through curves to a density; caves cut from it; villages and forts by jigsaw | seen: [wiki](https://minecraft.wiki/w/World_generation) |
| **No Man's Sky** | every place a function of its coordinates, from the shape of a planet to its animals; made in the background on all cores | seen: GDC 2017, [Murray](https://gdcvault.com/play/1024514/Building-Worlds-Using) and [McKendrick](https://gdcvault.com/play/1024265/Continuous-World-Generation-in-No). The talks were not watched |
| **Dwarf Fortress** | height, warmth, rain, drainage; rivers wear the hills down; beasts, then a history of peoples. Worlds that fail the wishes are thrown away | read: Adams 2015. **Things have a reason, and the game can tell it** |

## 3. Agents as authors
- Whole programs are the better thing to search for than levels. Siper, Khalifa and Togelius (seen: [arXiv 2608.17947](https://arxiv.org/abs/2608.17947), August 2026) let a language model breed generators for Sokoban, Zelda, Dangerous Dave and Lode Runner. When it could keep reusable pieces of code, mean final fitness rose in all eight comparisons. **What it found again and again was: validation, reachability, structural helpers.** One run cost about 25 dollars and 2.5 hours (read, section on cost).
- An author and a critic together beat an author alone at setting the dials of a 3D map generator (seen: [arXiv 2512.10501](https://arxiv.org/abs/2512.10501), 2025).
- Local rules learnt from examples look right but do not play right; a second part has to care for the goal (seen: [arXiv 2605.13570](https://arxiv.org/abs/2605.13570), 2026).

For Bones: the agent should write short rules, and the engine should bring exactly those three helpers, with an answer in words. A model at run time would break rule 1 (same bits) and needs a network.

## 4. Tools
| Tool | Has | Lacks, for us | Licence |
| --- | --- | --- | --- |
| Unreal PCG | a graph of points and attributes; grids of several sizes, while the game runs; grammars such as `{[A,B]:2, C:1}*`; "production-ready" since 5.7 (Nov 2025) ([modes](https://dev.epicgames.com/documentation/en-us/unreal-engine/using-pcg-generation-modes-in-unreal-engine), [grammar](https://dev.epicgames.com/documentation/en-us/unreal-engine/using-shape-grammar-with-pcg-in-unreal-engine), both read) | drawn by hand in an editor; nothing about whether a level can be played | not free |
| Houdini | everything, also WFC (Labs) (seen) | runs before the game; licence for its engine | not free |
| Blender, geometry nodes | meshes and instances; lists and bundles since 5.2 LTS (July 2026) ([seen](https://www.cgchannel.com/?p=177211)) | no levels, no game | GPL: ideas only |
| Unity | nothing of its own found; packages such as Edgar and Tessera, and node graphs in the store (seen) | – | varies |
| Godot | `FastNoiseLite`, tile maps with "terrains" that fit themselves (read) | a plan, a proof | MIT |
| Tiled | rules: if the map shows this, put that, with chances; terrains for edges ([read](https://doc.mapeditor.org/en/stable/manual/automapping/)) | a goal | GPL, its libtiled BSD: read the documents, not the code |
| LDtk | numbers for what a cell **means**, rules that paint them; its rules go up to 9 x 9 cells (seen) | a goal | MIT |

Two things all map tools agree on: **meaning and picture are two layers**, and rules are little drawings, not formulas. Nobody offers a proof that a level can be played.

## 5. What players complain about, and what helps
| Complaint | Where | What helps |
| --- | --- | --- |
| Ten thousand bowls of oatmeal: all different, all the same | K. Compton, [2016](https://galaxykate0.tumblr.com/post/139774965871/so-you-want-to-build-a-generator) (read). What counts is whether a person sees a difference | **Fewer and larger choices**, taken once for the whole level ([Oatmeal spice](https://www.boristhebrave.com/2026/07/05/oatmeal-spice/), July 2026, read): pick from a short list instead of a range; let some features be rare (rules first, exceptions after); tie choices to each other; choose per area |
| Nothing there: big and empty | Starfield: "the planets start to feel very samey" (B. Nesmith, [Oct 2025](https://www.gamesradar.com/games/rpg/starfield-designer-admits-bethesdas-space-epic-isnt-the-same-caliber-as-fallout-and-elder-scrolls-because-its-full-of-procedural-generation-the-planets-start-to-feel-very-samey), read) | promise something within so many metres, and check it |
| The same hut again | Starfield: "space quilts" (N. Purkeypile, [Aug 2026](https://www.videogameschronicle.com/news/i-dont-think-this-is-a-good-idea-veteran-bethesda-world-artist-says-starfield-having-1000-planets-was-the-wrong-move/), read) | a piece that people remember comes **once** in a world, or is changed inside; small pieces may repeat |
| Unfair: no way, too early, too much at once | common in roguelikes | proof, distance from the entrance, a curve of tension |
| A dead end and the whole way back | branching trees | loops with a one-way gate (Unexplored) |
| No reason for anything | – | large steps first, traces of causes: soil under a tree, a path where people walk |

Rabii and Cook 2023 ([doi](https://doi.org/10.1145/3582437.3582484)) ask why, with Kolmogorov complexity: many outputs of a small program need not hold much that is new.

## Not looked at
The talks themselves (video), books (Yu's *Spelunky*, Holleman's *Diablo II*), Hades beyond two articles, source code of any generator, stories and quests made by rule, music, and the newest learned worlds (videos that answer to keys). Costs in the first table are orders of size from the way the methods work, not measurements, except where a machine is named.
