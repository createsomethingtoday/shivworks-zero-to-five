# The 100 art styles in Bones: what works, what is missing

26 December 2026. All 100 were tried in small games of our own; pictures and details lie on the branches `v08/styles-made`, `-drawn`, `-form` and `-worlds`.

**Show** = can a Bones game show the style: 3 with what is there, 2 with some shader or drawing code of the game's own, 1 only roughly. **Art** = can an agent make its art from text alone: 3 yes, 2 partly, 1 hardly.

| | 3 | 2 | 1 | 0 |
| --- | --- | --- | --- | --- |
| Show | 51 | 46 | 3 | 0 |
| Art | 57 | 37 | 6 | 0 |

The marks come from the agents who made the pictures; nobody else has judged them yet.

## The gaps, each counted once

Days are the agents' own estimates for one agent, with tests and papers.

| | What is missing | Days | Risk | Proposal | Styles |
| --- | --- | --- | --- | --- | --- |
| A | Ready drawn, painted and handmade looks: ink lines, hard tones, hatching, paper, watercolour, oil, clay, yarn, leaded glass, chosen in one line | 10 | middle | 0.8 | 01, 13, 14, 15, 16, 17, 19, 21, 22, 23, 24, 25, 27, 28, 30, 31, 39, 40, 41, 47, 52, 54, 62 |
| B | The same looks on living figures, and paint that sticks to things that move | 9 | high | 0.8 if there is room, else after | 21, 23, 24, 27, 28, 30, 34, 36, 41, 46, 47, 63, 68, 78, 79 |
| C | Craft of pixel art: ramps, painters, a check for colours and sizes, pixel letters | 5 | low | 0.8 | 02, 03, 04, 05, 06, 07, 09, 93, 94, 100 |
| D | A pixel picture as a lit thing in 3D, and screen effects over 2D games | 4 | low | 0.8 | 02, 03, 04, 05, 06, 07, 09, 11, 94 |
| E | Text that turns, bends and has thick rims; typewriter, pixel and seven-bar letters; gloss on buttons | 6 | low | 0.8 | 72, 80, 82, 83, 86, 87, 95, 97 |
| F | Skin with a colour texture, so that bought or scanned people look right | 2 | low | 0.8 | 35, 64, 65, 66 |
| G | Lamps no longer draw stripes at a flat angle | 1.5 | middle | 0.8 | 51, 57, 58 |
| H | Colours that arrive as written, vertex colours in own shaders, a parallel camera | 4 | middle | 0.8 | 01, 13, 14, 15, 16, 17, 19, 21, 23, 24, 30, 31, 39, 41, 43, 47, 52, 62 |
| I | Scenes and materials: wall cracks and metals at the right size, facets for the ground, plants as a block, fog of two colours, clear car windows, small faults | 8 | low | 0.8 | 32, 35, 39, 40, 51, 54, 55, 60, 62, 64, 65, 66, 67, 69, 86, 88, 89, 92 |
| J | Bad-camera effects (bent lens, night green, tape) and early-console wobble | 4.5 | low | 0.8 | 08, 86, 97 |
| K | Screen effects that know which thing a pixel belongs to | 4 | middle | 0.8 if there is room, else after | 21, 22, 23, 30, 41, 50 |
| L | Cartoon bodies and faces: hardly any nose, long arms, limbs that stretch; people of blocks | 8 | middle | 0.8 if there is room, else after | 33, 36, 37, 59, 61 |
| M | Gear and printed clothes: helmets, numbers, camouflage, stronger builds | 8 | low | 0.8 if there is room, else after | 55, 57, 64, 68, 70 |
| N | Smooth ground that can be dug | 5 | middle | 0.8 if there is room, else after | 99 |
| O | Brush, blur and shadow in drawings; panes and borders from a drawing; cutting out pictures | 10 | low | 0.8 if there is room, else after | 26, 30, 72, 73, 76, 77, 96 |
| P | A film player with sound | 5 | middle | later | 49, 50 |
| Q | An anime head with hair and expressions | 9 | high | later | 78, 79 |
| R | A drawing hand for moving cartoons | 6 | high | later | 11, 12, 18, 20 |
| S | Other worlds in space, rings, stars; seams along a hull; small helpers for shots and lines | 7 | low | later | 10, 67, 91, 100 |
| T | Tracing film into outlines | 5 | high | later | 50 |

## All 100

| No. | Style | Show | Art | Gaps | What is missing or poor |
| --- | --- | --- | --- | --- | --- |
| 01 | One-bit dithering | 2 | 3 | A H | no ready effect |
| 02 | Four-tone handheld | 3 | 3 | C D | nothing holds a picture to its four colours: a fifth slipped in once and I saw it only by eye |
| 03 | 8-bit tiles | 3 | 3 | C D | no palette check, no pixel font |
| 04 | 16-bit landscapes | 3 | 2 | C D | hero has 4 steps set by hand; a cast with many movements is the main thing that is missing. The crown is a little noisy |
| 05 | Detailed arcade sprites | 3 | 2 | C D | the machine convinces, people do not: no soldiers with 20 drawings for a movement |
| 06 | HD-2D dioramas | 2 | 3 | C D | no lit pixel picture in 3D as one call. Leaves look striped |
| 07 | ASCII and glyphs | 3 | 3 | C D | no font of fixed width |
| 08 | PlayStation-era 3D | 2 | 3 | J | corners jump on a raster of 320 x 240. Textures do **not** warp: no way to switch perspective off for them |
| 09 | Sprites in 3D rooms | 2 | 2 | C D | as 06; enemies have one side and 2 drawings, not 8 sides |
| 10 | Vector arcade | 3 | 3 | S | a line with corners as one call |
| 11 | Rubber hose cartoons | 2 | 2 | D R | seen from one side only; every movement is a formula. A figure that turns, or changes shape as in the first sample, is the main thing that is missing |
| 12 | Hand-drawn animation | 2 | 2 | R | the same. The backdrop is soft where the samples are full of detail |
| 13 | Bold comic inks | 2 | 3 | A H | lines come from depth and normals; parts of one mesh that lie flat on each other get none |
| 14 | Halftone | 2 | 3 | A H | – |
| 15 | Clear line | 2 | 3 | A H | – |
| 16 | Pencil | 2 | 3 | A H | hands of real drawers leave things out; this draws everything alike |
| 17 | Ink wash | 2 | 2 | A H | brushwork is too even: no single stroke that is a branch, crown looks like stones |
| 18 | Illuminated manuscripts | 2 | 3 | R | no such script; faces are plain beside the first sample |
| 19 | Woodcut and engraving | 2 | 3 | A H | – |
| 20 | Pen doodles | 2 | 3 | R | kinds repeat when one looks for long |
| 21 | Watercolor washes | 2 | 3 | A B H K | The effect cannot tell the hero from the ground, so the game must tell it where the hero is or he dissolves. Hills look a little spotted |
| 22 | Expressive oil painting | 2 | 2 | A K | Faces: at this size a head is five strokes. Strokes ride with the ground; what moves on its own swims under them a little |
| 23 | Gouache storybook | 2 | 2 | A B H K | The paint is right, the drawing is not: a storybook lives from its figures, and these are plain |
| 24 | Atmospheric digital painting | 2 | 2 | A B H | Painted plants and creatures in front; ours are simple shapes seen against light |
| 25 | Cut paper | 3 | 3 | A | Nothing for the look. Torn edges were not tried |
| 26 | Found-image collage | 2 | 1 | O | The found pictures. Here four old ones, all in the public domain: Dürer 1515, Vesalius 1543, Bruegel 1565, Haeckel 1904. No tool cuts one out |
| 27 | Claymation | 2 | 3 | A B | Thin things (grass) stay plain green blades. Figures of `cast` cannot be clay |
| 28 | Yarn and textiles | 2 | 3 | A B | Stitches lie box-wise and break at edges. Grass is not wool |
| 29 | Handcrafted miniature sets | 3 | 3 |  | Nothing big |
| 30 | Stained-glass mosaics | 2 | 2 | A B H K O | Panes fall by chance; a glazier cuts them along eyes, folds and leaves. Lead edges are a little jagged |
| 31 | Cel shading | 2 | 2 | A H | Folds and hands are those of a 3D model, not drawn ones. Hatching, tapering lines and poses held for several pictures were not tried |
| 32 | Faceted low poly | 3 | 3 | I | The ground of a scene is always smooth; hills had to be models |
| 33 | Voxel art | 2 | 2 | L | Nothing in the engine makes people of cells. A face of 5 cm cells is hard to read |
| 34 | Hand-painted 3D surfaces | 2 | 1 | B | The strokes are one pattern for everything, so wood, stone and cloth look alike, a little like marble. Painted wear, seams and moss need painted textures (PNG in glTF; Bones loads them) |
| 35 | Photorealism | 1 | 1 | F I | The face is that of an older game, the car's windows are opaque and its paint is dull, the house is a toy. Trees, grass and rain are good. See "People" |
| 36 | Sculpted cartoon 3D | 2 | 2 | B L | Limbs cannot stretch one by one. The face stays that of an adult with large eyes |
| 37 | Chibi proportions | 3 | 2 | L | Noses, cheekbones and lips are too adult; the style wants a face with almost none |
| 38 | Miniature dioramas | 3 | 3 |  | Nothing of weight |
| 39 | Atmospheric minimalism | 2 | 3 | A H I | The engine's fog has one colour, not one for near and one for far |
| 40 | Folded-paper sculpture | 2 | 2 | A I | A stranger may say "low poly": the person has no folds, the leaves have too few |
| 41 | Backlit silhouettes | 2 | 3 | A B H K | Nothing big |
| 42 | Geometric minimalism | 3 | 3 |  | Nothing |
| 43 | Impossible architecture | 2 | 3 | H | A parallel camera |
| 44 | Diagrammatic maps | 3 | 3 |  | Nothing |
| 45 | Instrument displays | 3 | 3 |  | Nothing |
| 46 | Selective color | 3 | 3 | B | Nothing. For a game in full colours that turns grey, `Look` of `gfx` was not tried |
| 47 | Vaporwave | 2 | 2 | A B H | The bust is a sketch of one; good statues need a sculptor's hand or a file |
| 48 | Playable typography | 3 | 3 |  | Nothing |
| 49 | Live-action video | 1 | 1 | P | A film player with sound; and the film |
| 50 | Rotoscoped illustration | 2 | 1 | K P T | Film from outside. Colour goes by brightness, not by thing: skin and jacket get one colour |
| 51 | Art Deco | 3 | 2 | G I | The statues are plain pegs. Thin brass lines shimmer |
| 52 | Psychedelic surrealism | 2 | 2 | A H | A strong first look, but the drawn density of the samples is missing. The ink grows soft black smudges on low hills |
| 53 | Cyberpunk noir | 3 | 2 |  | The street is bare next to the samples; a gap shows blue sky |
| 54 | Synthwave | 2 | 3 | A I | Nothing of weight |
| 55 | Industrial steampunk | 3 | 2 | I M | Brushed copper looks like wood. The person has no goggles, no tools |
| 56 | Brutalist architecture | 3 | 3 |  | The same crack repeats in the concrete |
| 57 | Atomic-age retrofuturism | 3 | 2 | G M | Stripes on dress and wall (gap 5). No printed patterns on cloth |
| 58 | Biomechanical horror | 3 | 2 | G | Large forms yes. The fine relief of tendon and bone that carries the style, no: that wants a sculpted model with a normal map |
| 59 | Grotesque fairy tales | 3 | 2 | L | Arms cannot be made longer than the body wants, and that is the very mark of the giants in this style |
| 60 | Gothic fantasy | 3 | 2 | I | Little ornament: no figures, no tracery in the towers |
| 61 | Modular block worlds | 3 | 3 | L | Grass has no fringe over the edge of a block |
| 62 | Old-school low-poly RPGs | 2 | 2 | A H I | People have too many corners for the time |
| 63 | Sculpted fantasy worlds | 3 | 2 | B | The willow is a mushroom with strips. The person is built like anybody; the thick shoulders and hands of this style are missing |
| 64 | Tactical equipment realism | 3 | 2 | F I M | Recognised at once, but plain. The tank's steel looks brushed like wood, the faces are waxy, no camouflage on cloth |
| 65 | Cinematic naturalism | 1 | 1 | F I | Light and depth are right, the face is not. See "People" |
| 66 | Grounded fantasy realism | 3 | 2 | F I | From behind and from five metres it holds. From the front it falls to the level of 65. The castle's walls are blank |
| 67 | Hard-surface science fiction | 3 | 2 | I S | panel lines go in one by one; no tool that cuts seams along a shape. The nose is a plain box |
| 68 | Heroic stylization | 2 | 2 | B M | bodies stay near life: no exaggerated build; hammer and bracers only exist for `look facet`; `vfx` has slashes and trails, but no band that winds up like a whirl |
| 69 | Soft cartoon environments | 3 | 3 | I | the people look like dolls beside the furniture |
| 70 | Broadcast sports | 2 | 2 | M | no number on a shirt: it is a board behind the back; players stand and run stiffly |
| 71 | Technical visualization | 3 | 3 |  | nothing |
| 72 | Living atlases | 2 | 3 | E O | no text along a curve in `ui`; no borders from a grid of owners |
| 73 | Model-scale strategy | 3 | 3 | O | the border band is 17 lines of its own |
| 74 | Oblique sprite scenery | 3 | 2 |  | clean cartoon drawings, not the rich painted machines of the samples |
| 75 | Map tokens and pawns | 3 | 3 |  | nothing |
| 76 | Flat cartoon illustration | 3 | 3 | O | People and lips were not tried |
| 77 | Illustrated card faces | 3 | 2 | O | The pictures are clean and flat, not lavish: no brush, no texture, no soft shadow in `draw` |
| 78 | Anime portrait dialogue | 3 | 2 | B Q | at first sight right, at second stiff: one front view, one pose, one uniform. Nobody would call the drawing good |
| 79 | Luminous 3D anime | 2 | 2 | B Q | reads as anime, but as a cheap doll: the face is dull, neck and arms are too lifelike, the bands also catch the folds. With the ready heads it would be 1 |
| 80 | Simulated desktops | 3 | 3 | E | no pixel or typewriter face: the letters are too smooth for an old machine |
| 81 | Virtual tabletops | 3 | 3 |  | nothing |
| 82 | Game show graphics | 2 | 3 | E | `ui` cannot turn, bend or thickly rim text, and the round display faces work only for titles that it sets itself |
| 83 | Neon rhythm notation | 3 | 3 | E | nothing |
| 84 | Abstract training arenas | 3 | 3 |  | the hand is crude |
| 85 | Interlocking toy bricks | 3 | 3 |  | a brick builder would save much counting: the walls have two gaps from my sums |
| 86 | Found footage | 2 | 3 | E I J | no ready camera looks; no typewriter face for the stamp |
| 87 | Retro electronic displays | 3 | 3 | E | no display digits in the engine |
| 88 | Furnished room boxes | 3 | 3 | I | nothing |
| 89 | Cutaway dollhouses | 3 | 3 | I | nothing |
| 90 | Rounded toy mascots | 3 | 3 |  | the vinyl kind works; plush would need `fluid.Strands` on moving bodies, not tried |
| 91 | Astronomical vistas | 2 | 3 | S | `globe.View` draws one Earth-like world from orbit with air and clouds (not tried here); other worlds, several at once, rings and a sky of stars alone are missing |
| 92 | Everyday simulation realism | 3 | 2 | I | fittings are there, but smooth and clean like a toy: no dirt, scratches or small screws where a hand works |
| 93 | Tiny pixel icons, hordes | 3 | 3 | C | – |
| 94 | Mixed resolutions | 2 | 3 | C D | as 06. Snow hills are angular |
| 95 | Frutiger Aero | 2 | 3 | E | no gloss in `ui.Paint`, no theme with it; the room lies in a slight haze |
| 96 | Ornate illustrated interfaces | 3 | 2 | O | The same: gold is a gradient, not painted gold |
| 97 | Analog science fiction | 2 | 3 | E J | no typewriter or pixel face |
| 98 | Crowded search scenes | 3 | 3 |  | mounds of things, not a scene with small stories |
| 99 | Sculpted voxel terrain | 2 | 3 | N | the engine has no smooth ground that one can dig: `voxel` is cubes, `terrain` is heights |
| 100 | Bullet hell | 3 | 3 | C S | nothing makes patterns; portrait of the keeper is a stretched small picture |
