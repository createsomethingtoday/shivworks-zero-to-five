# fewer

A mesh with fewer triangles that looks the same, and says how much it does not. It works a little at a time, so a game can do it while it runs. For engine packages: `gfx` makes the levels of many copies with it, `vgeo.simplify`, `lods` and `build` rest on it.

```blood
let c = fewer.Chain.of(soup, radius, 1.0)          // soup: welded places, corners with their looks, triangles; 1.0: a matt surface
while !c.over {
    if c.step(16000) is .Some(l) { }               // l.soup, about two fifths of the triangles of the last; l.error and l.shape in the mesh's own units
}
let (small, error) = fewer.reduce(soup, 500, 1.0e30, false)      // all at once, down to 500 triangles
```

**How.** The edge whose loss moves the surface least goes first; creases, borders and seams of textures hold their line, and nothing that would fold or tear the surface is done. The same mesh gives the same bits, however the work is cut up.

**What `error` means.** `Chain` measures each level against the first mesh, at every corner of it: how far away the nearest triangle of the level is, how much the normal, the colour and the place on the texture differ there, and over how wide a place. The eye adds up a small spot, how strange it is by how large it is, so a place counts as its width times the root of its strangeness. A normal is stranger on what shines (`shine`): brass keeps triangles that plaster loses. `Chain.of_all` measures for several surfaces at once: `l.errors` has one for each, and the levels are made only once. One corner in fifty may look stranger than `error`, none lies further off. A wide flat face counts as wrong by a quarter of its width as soon as it leaves its plane by a thousandth of it: a plate often lies a millimetre before another, and one that leans by less than a pixel would let the other through. `shape` is the surface alone, for shadows. Show a level where `error` is under a pixel. Open borders stay where they are, so two meshes that meet still do.

**Numbers.** 1.7 to 2 microseconds a triangle for a whole chain, measuring included, on one core of an Intel Core Ultra 9 285K, native; a step of 16,000 takes 0.4 to 0.8 ms. It needs about 200 bytes a triangle while it works (estimated from its tables).

**Limits.** Skin weights are not weighed, only carried along (`src` tells where a corner came from). Heaps of small loose pieces keep most of their triangles. A chain ends when a level is wrong by half the radius.

**Read.** Garland and Heckbert 1997 and 1998 (quadric error, and attributes). Hoppe 1999 (wedges). Ericson 2005 (nearest point on a triangle). Ricco 1877 (small spots add up).
