"""The two faces of points: pixel5, letters of 5 by 7 in cells of 6 by 8, and pixel8, of 7 by 7 in cells of 8 by 8."""
import os, math
from pathops import Path, PathPen, op, PathOp
from fontTools.pens.ttGlyphPen import TTGlyphPen
import parts
HERE = os.path.dirname(os.path.abspath(__file__))
U = 128                      # units to a point; 8 points to an em
TOP = 3                      # rows kept above a capital, for its accent

def art(file):
    """Name to a set of points (x, row), row 0 at the top of a capital."""
    out = {}
    for block in open(os.path.join(HERE, file), encoding='utf8').read().strip().split('\n\n'):
        rows = [l.split() for l in block.split('\n')]
        for l in rows[1:]: assert len(l) == len(rows[0]) and len(set(map(len, l))) == 1, (file, l)
        for i, name in enumerate(rows[0]): out[name] = {(x, y) for y, l in enumerate(rows[1:]) for x, p in enumerate(l[i]) if p == '#'}
    return out

class Grid(parts.Cell):
    def whole(c, v): return math.floor(v + 0.5)
    def dash(c, step): return 1
    def shade(c, k):
        w, h = int(c.x1), int(c.y1 - c.y0)
        on = {1: lambda x, y: (x % 4, y % 4) in ((0, 1), (2, 3)) if w == 8 else (x + y * 2) % 4 == 0 and y % 2 == 0, 2: lambda x, y: (x + y) % 2 == 0, 3: lambda x, y: x % 2 == 0 or y % 2 == 0}[k]
        return [(x, c.y0 + y, x + 1, c.y0 + y + 1) for y in range(h) for x in range(w) if on(x, y)]

def signs(file, marks, wide):
    a = art(file); m = art(marks)
    g = {ord(k): v for k, v in a.items()}
    g[32] = g[0xa0] = set(); g[0xad] = g[0x2010] = g[0x2011] = g[ord('-')]
    for c, like in ((0xb4, 'acute'), (0xa8, 'diaeresis'), (0xaf, 'macron'), (0xb8, 'cedilla'), (0x2c6, 'circumflex'), (0x2dc, 'tilde'), (0x2d8, 'breve'), (0x2d9, 'dot'), (0x2da, 'ring'), (0x2db, 'ogonek'), (0x2c7, 'caron'), (0x2dd, 'double')):
        g[c] = {(x, y + (7 if like in parts.BELOW else 0)) for x, y in m[like]}
    for c in parts.LATIN:
        s = parts.split(c)
        if c in g or not s: continue
        base, mark = g[ord(s[0])], s[1]
        top = min(y for _, y in base)
        if mark == 'hook':
            # Room for the hook: narrow letters move aside.
            dx = {'l': -1 if wide == 6 else 0}.get(s[0], 0); base = {(x + dx, y) for x, y in base}
            g[c] = base | {(x + (0 if s[0] in 'Lldt' else 0), y) for x, y in m['hook']}
            continue
        if mark == 'turned': g[c] = base | {(x, y - 2) for x, y in m['acute']}; continue
        foot = max(y for _, y in base)
        dy = foot + 1 if mark in parts.BELOW else top - 3
        g[c] = base | {(x, y + dy) for x, y in m[mark]}
    g[0x13f] = g[ord('L')] | {(3, 3)} | ({(4, 3)} if wide == 8 else set()); g[0x140] = {(x - 1, y) for x, y in g[ord('l')]} | {(4 if wide == 6 else 5, 3)} | ({(6, 3)} if wide == 8 else set())
    g[0x149] = g[ord('n')] | {(0, 0)}
    cell = Grid(0, -1, wide, 7, *((1, 2, 1, 1) if wide == 6 else (2, 4, 1, 2)))
    for c in parts.BOXES:
        f = parts.frame(cell, c)
        pts = set()
        def fill(rects, on):
            for x0, y0, x1, y1 in rects:
                # Lines of an odd width in a cell of an even one lie half a point aside.
                x0, x1, y0, y1 = (math.floor(v + 1e-6) if wide == 6 else round(v) for v in (x0, x1, y0, y1))
                for x in range(max(x0, 0), min(x1, wide)):
                    for y in range(max(y0, -1), min(y1, 7)): (pts.add if on else pts.discard)((x, 6 - y))
        if f:
            fill(f[0], True); fill(f[1], False); fill(f[2], True)
        elif c < 0x2571:
            # Rounded corners: the square one without its corner.
            sq = {0x256d: 0x250c, 0x256e: 0x2510, 0x256f: 0x2518, 0x2570: 0x2514}[c]
            pts = set(g[sq]); xs = [2] if wide == 6 else [3, 4]; ys = [3] if wide == 6 else [3, 4]
            right, down = c in (0x256d, 0x2570), c in (0x256d, 0x256e)
            cx, cy = (min(xs) if right else max(xs)), (min(ys) if down else max(ys))
            pts.discard((cx, cy))
        else:
            for y in range(8):
                x = round(y * (wide - 1) / 7)
                if c != 0x2572: pts.add((wide - 1 - x, y))
                if c != 0x2571: pts.add((x, y))
        g[c] = pts
    return g

def outline(pts):
    p = Path(); pen = p.getPen()
    for y in {y for _, y in pts}:
        xs = sorted(x for x, r in pts if r == y); i = 0
        while i < len(xs):
            j = i
            while j + 1 < len(xs) and xs[j + 1] == xs[j] + 1: j += 1
            x0, x1, y0, y1 = xs[i] * U, (xs[j] + 1) * U, (6 - y) * U, (7 - y) * U
            pen.moveTo((x0, y0)); pen.lineTo((x0, y1)); pen.lineTo((x1, y1)); pen.lineTo((x1, y0)); pen.closePath()
            i = j + 1
    p.simplify(fix_winding=True, keep_starting_points=False)
    t = TTGlyphPen(None); p.draw(t)
    return t.glyph()

def packed(g):
    """The points as text: for each sign its first row, counted from three above a capital, and two hex digits a row, the left point highest; `@` and a number where the code points jump."""
    out, last = [], None
    for c in sorted(g):
        if last is None or c != last + 1: out.append(f'@{c:x}')
        last = c
        ys = [y for _, y in g[c]]
        if not ys: out.append('-'); continue
        a, b = min(ys), max(ys)
        assert -TOP <= a and b <= 9, (chr(c), a, b)
        out.append(f'{a + TOP:x}' + ''.join(f'{sum(0x80 >> x for x, r in g[c] if r == y):02x}' for y in range(a, b + 1)))
    return ' '.join(out)

def build(out):
    made, text = [], '''namespace letters

// Made by drawn/make.py from drawn/pixel5.txt and drawn/pixel8.txt: change those and run it again.

/// Letters of 5 by 7 points in cells of 6 by 8, as on the small displays of machines. For `letters.dots`.
pub const PIXEL5: str = "%s"

/// Letters of 7 by 7 points in cells of 8 by 8 with stems of two, as on home computers. For `letters.dots`.
pub const PIXEL8: str = "%s"
'''
    sets = []
    for name, wide in (('pixel5', 6), ('pixel8', 8)):
        g = signs(name + '.txt', name.replace('pixel', 'marks') + '.txt', wide)
        for c, p in g.items(): assert all(0 <= x < wide for x, _ in p) or not p, (name, chr(c), sorted(p))
        sets.append(packed(g))
        glyphs = {'.notdef': outline(g[0xfffd])}; cmap = {}
        for c in sorted(g): n = f'u{c:04x}'; glyphs[n] = outline(g[c]); cmap[c] = n
        f = parts.font(name, wide * U, glyphs, cmap, 8 * U, 10 * U, 3 * U, bytes([1, 1, 0, 8]))
        f.save(os.path.join(out, name + '.ttf')); made.append((name, f))
    open(os.path.join(HERE, '..', 'pixels.blood'), 'w', encoding='utf8').write(text % tuple(sets))
    return made
