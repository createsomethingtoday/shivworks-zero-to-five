"""What the drawn faces share: which letters are made of a letter and a mark, and how a file is put together."""
import unicodedata
from fontTools.fontBuilder import FontBuilder
from fontTools.ttLib import newTable
from fontTools.ttLib.tables.DefaultTable import DefaultTable

MARKS = {0x300: 'grave', 0x301: 'acute', 0x302: 'circumflex', 0x303: 'tilde', 0x308: 'diaeresis', 0x30a: 'ring', 0x30c: 'caron', 0x306: 'breve', 0x304: 'macron',
         0x307: 'dot', 0x30b: 'double', 0x327: 'cedilla', 0x328: 'ogonek', 0x326: 'comma'}
BELOW = ('cedilla', 'ogonek', 'comma')
# Letters with a comma below that Unicode calls a cedilla, and those whose caron is written as a hook.
COMMA = 'ĢģĶķĻļŅņŖŗ'
HOOK = 'ďľťĽ'
LATIN = [c for c in range(0xc0, 0x180)] + [0x218, 0x219, 0x21a, 0x21b]
BOXES = list(range(0x2500, 0x25a0))

def split(c):
    """The letter and the mark of an accented letter, or None."""
    d = unicodedata.normalize('NFD', chr(c))
    if len(d) != 2 or ord(d[1]) not in MARKS: return None
    base, mark = d[0], MARKS[ord(d[1])]
    if chr(c) in COMMA: mark = 'comma'
    if chr(c) == 'ģ': mark = 'turned'
    if chr(c) in HOOK: mark = 'hook'
    if mark not in BELOW and base in 'ij': base = {'i': 'ı', 'j': 'ȷ'}[base]
    return base, mark

# Which arms a box-drawing sign has: left, right, up, down; 1 light, 2 heavy, 3 double.
def arms(c):
    n = unicodedata.name(chr(c)).replace('BOX DRAWINGS ', '')
    if 'DASH' in n or 'ARC' in n or 'DIAGONAL' in n: return None
    a = {'LEFT': 0, 'RIGHT': 0, 'UP': 0, 'DOWN': 0}
    w = {'LIGHT': 1, 'HEAVY': 2, 'DOUBLE': 3, 'SINGLE': 1}
    side = {'HORIZONTAL': ('LEFT', 'RIGHT'), 'VERTICAL': ('UP', 'DOWN'), 'LEFT': ('LEFT',), 'RIGHT': ('RIGHT',), 'UP': ('UP',), 'DOWN': ('DOWN',)}
    words = n.replace(' AND ', ' ').split()
    # The weight stands before the sides in some names and behind them in others.
    if words[0] in w and not any(x in w for x in words[1:]):
        for x in words[1:]:
            for s in side[x]: a[s] = w[words[0]]
        return a['LEFT'], a['RIGHT'], a['UP'], a['DOWN']
    for part in n.split(' AND '):
        p = part.split()
        k = next((w[x] for x in p if x in w), None)
        for x in p:
            for s in side.get(x, ()): a[s] = k
    return a['LEFT'], a['RIGHT'], a['UP'], a['DOWN']

class Cell:
    """The box a sign for frames fills: its corners, y up, the thickness of light and heavy lines, and of the two lines of a double one with the gap between them."""
    def __init__(c, x0, y0, x1, y1, light, heavy, thin, gap, over=0):
        c.x0, c.y0, c.x1, c.y1, c.w, c.thin, c.gap, c.over = x0, y0, x1, y1, {1: light, 2: heavy, 3: thin * 2 + gap}, thin, gap, over
    def whole(c, v): return v
    def dash(c, step): return step * 0.36
    def shade(c, k): return dither(c, k)
    def band(c, w, mid):
        a = mid - w / 2
        return a, a + w

def frame(c, code):
    """A sign for frames as three lists of rectangles (x0, y0, x1, y1): put on, take away, put on again. None for arcs and diagonals."""
    n = unicodedata.name(chr(code))
    mx, my = (c.x0 + c.x1) / 2, (c.y0 + c.y1) / 2
    X0, X1, Y0, Y1 = c.x0 - c.over, c.x1 + c.over, c.y0 - c.over, c.y1 + c.over
    if code >= 0x2580: return blocks(c, code), [], []
    if 'ARC' in n or 'DIAGONAL' in n: return None
    if 'DASH' in n:
        k = {'DOUBLE': 2, 'TRIPLE': 3, 'QUADRUPLE': 4}[n.split()[3]]
        w = c.w[2 if 'HEAVY' in n else 1]
        out = []
        for i in range(k):
            if 'HORIZONTAL' in n:
                s = (c.x1 - c.x0) / k; g = c.dash(s); a = c.x0 + i * s + g / 2; y = c.band(w, my); out.append((c.whole(a), y[0], c.whole(a + s - g), y[1]))
            else:
                s = (c.y1 - c.y0) / k; g = c.dash(s); a = c.y0 + i * s + g / 2; x = c.band(w, mx); out.append((x[0], c.whole(a), x[1], c.whole(a + s - g)))
        return out, [], []
    l, r, u, d = arms(code)
    on, off, again = [], [], []
    def reach(own, opposite, a, b):
        """How far beyond the middle an arm goes, to close the corner with what crosses it."""
        across = max(a, b)
        if across == 3 and own != 3 and a == b and not opposite: return -(c.gap / 2)
        return max(c.w[k] for k in (a, b) if k) / 2 if (a or b) else 0
    for k, opp, a, b, side in ((l, r, u, d, 'l'), (r, l, u, d, 'r'), (u, d, l, r, 'u'), (d, u, l, r, 'd')):
        if not k: continue
        e = reach(k, opp, a, b)
        def arm(w, e, mid=0):
            if side in 'lr':
                y = c.band(w, my)
                return (X0, y[0], mx + e, y[1]) if side == 'l' else (mx - e, y[0], X1, y[1])
            x = c.band(w, mx)
            return (x[0], my - e, x[1], Y1) if side == 'u' else (x[0], Y0, x[1], my + e)
        if k == 3:
            on.append(arm(c.w[3], e))
            # The gap of a double arm runs into the gap of another; one light line across closes it.
            off.append(arm(c.gap, c.gap / 2 if 3 in (a, b) or opp == 3 else (-c.w[1] / 2 if (a or b) else 0)))
        else: again.append(arm(c.w[k], e))
    return on, off, again

def blocks(c, code):
    X, Y = c.x1 - c.x0, c.y1 - c.y0
    def r(a, b, e, f): return (c.x0 + X * a, c.y0 + Y * b, c.x0 + X * e, c.y0 + Y * f)
    if code == 0x2580: return [r(0, .5, 1, 1)]
    if code <= 0x2588: return [r(0, 0, 1, (code - 0x2580) / 8)]
    if code <= 0x258f: return [r(0, 0, (0x2590 - code) / 8, 1)]
    if code == 0x2590: return [r(.5, 0, 1, 1)]
    if code == 0x2594: return [r(0, 7 / 8, 1, 1)]
    if code == 0x2595: return [r(7 / 8, 0, 1, 1)]
    if code <= 0x2593: return c.shade(code - 0x2590)
    q = {0x2596: 'c', 0x2597: 'd', 0x2598: 'a', 0x2599: 'acd', 0x259a: 'ad', 0x259b: 'abc', 0x259c: 'abd', 0x259d: 'b', 0x259e: 'bc', 0x259f: 'bcd'}[code]
    return [{'a': r(0, .5, .5, 1), 'b': r(.5, .5, 1, 1), 'c': r(0, 0, .5, .5), 'd': r(.5, 0, 1, .5)}[k] for k in q]

def font(name, advance, glyphs, cmap, upem, ascent, descent, note, lib=None):
    """`glyphs`: name to a glyf glyph, `.notdef` first. `note`: the bytes of the table Bone, which tells `ui` what kind of face it is."""
    fb = FontBuilder(upem, isTTF=True)
    fb.setupGlyphOrder(list(glyphs))
    fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyphs)
    g = fb.font['glyf']
    fb.setupHorizontalMetrics({k: (advance(k) if callable(advance) else advance, getattr(g[k], 'xMin', 0) if g[k].numberOfContours else 0) for k in glyphs})
    fb.setupHorizontalHeader(ascent=ascent, descent=-descent)
    fb.setupNameTable({'familyName': 'Bones ' + name.capitalize(), 'styleName': 'Regular', 'uniqueFontIdentifier': 'Bones ' + name, 'fullName': 'Bones ' + name.capitalize(), 'psName': 'Bones' + name.capitalize(), 'version': 'Version 1.0', 'copyright': 'Drawn for Bones. MIT, as the engine.'}, mac=False)
    fb.setupOS2(sTypoAscender=ascent, sTypoDescender=-descent, usWinAscent=ascent, usWinDescent=descent)
    fb.setupPost(isFixedPitch=0 if callable(advance) else 1, keepGlyphNames=False)
    if note:
        t = DefaultTable('Bone'); t.data = note; fb.font['Bone'] = t
    fb.font['head'].created = fb.font['head'].modified = 3849984000
    fb.font.recalcTimestamp = False
    return fb.font

def dither(c, k):
    """A shade as small squares, a quarter, half and three quarters of them full."""
    nx, ny = 6, round(6 * (c.y1 - c.y0) / (c.x1 - c.x0) / 2) * 2
    sx, sy = (c.x1 - c.x0) / nx, (c.y1 - c.y0) / ny
    return [(c.x0 + x * sx, c.y0 + y * sy, c.x0 + (x + 1) * sx, c.y0 + (y + 1) * sy) for y in range(ny) for x in range(nx) if ((x + y) % 2 == 0 and (k > 1 or y % 2 == 0)) or (k == 3 and y % 2 == 1)]
