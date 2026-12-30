"""The faces of lines, terminal and typewriter, and the displays of bars, seven and fourteen.

terminal.txt and typewriter.txt hold one sign a line: the sign, then what the pen does, in thousandths of an em, y up from the foot of the letters.
  M x y  goes there    L x y  a line    H x, V y  a level, an upright one    C x y x y x y  a curve    Z  closes
  J x y  a quarter of a round that sets out upright and arrives level    G x y  one that sets out level and arrives upright
  O x0 y0 x1 y1  a whole round    D x y r  a dot    P …  a filled shape instead of a line
  ;  begins anew: W40 another pen, K0,490 cuts off what lies below and above, @n sx sy dx dy  the sign n, R n  the sign n upside down
A sign that typewriter.txt lacks is that of terminal.txt with the pen of the typewriter."""
import math, os, re, unicodedata
from pathops import Path, PathVerb, LineCap, LineJoin, op, PathOp
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.pens.transformPen import TransformPen
import parts
HERE = os.path.dirname(os.path.abspath(__file__))
MARKS = {
    'grave': 'M210 730 L340 590', 'acute': 'M390 730 L260 590', 'circumflex': 'M168 588 L300 712 L432 588', 'caron': 'M168 716 L300 592 L432 716',
    'tilde': 'M150 612 C190 722 258 712 300 658 C342 604 410 594 450 706', 'diaeresis': 'D192 660 56 D408 660 56', 'ring': 'W56 O206 566 394 754',
    'breve': 'M160 736 C176 566 424 566 440 736', 'macron': 'M150 654 H450', 'dot': 'D300 662 60', 'double': 'M206 590 L282 736 M372 590 L448 736',
    'cedilla': 'W56 M312 10 L290 -66 C372 -62 402 -100 384 -146 C364 -196 292 -204 206 -180', 'ogonek': 'W56 M420 20 C338 -60 330 -170 436 -172 C466 -172 488 -166 508 -156',
    'comma': 'W72 M322 -84 L272 -222', 'hook': 'W70 M548 720 L516 540', 'turned': 'W72 M272 588 L322 730',
}

class Pen:
    def __init__(s, signs, width, round_, k): s.signs, s.width, s.round, s.k, s.done = signs, width, round_, k, {}
    def sign(s, n):
        if n not in s.done: s.done[n] = s.draw(s.signs[n])
        return s.done[n]
    def draw(s, text, scale=1.0):
        out = Path()
        for g in text.split(';'):
            w, cut = s.width, None
            t = g.split()
            while t and re.match(r'^[WK]-?\d', t[0]):
                a = t.pop(0)
                if a[0] == 'W': w = float(a[1:]) * s.width / 80
                else: cut = [float(v) for v in a[1:].split(',')]
            if not t: continue
            if t[0][0] == '@' and len(t[0]) > 1:
                v = [float(x) for x in t[1:]] or [1, 1, 0, 0]
                # Small signs are drawn anew with a pen that stays strong enough to be seen.
                p = s.sign(t[0][1:]) if v[0] == 1 else Pen(s.signs, s.width * (1.25 if v[0] < 0.65 else 1.12), s.round, s.k).sign(t[0][1:])
                q = moved(p, (v[0], 0, 0, v[1], v[2], v[3]))
            elif t[0][0] == 'R' and len(t[0]) > 1: q = moved(s.sign(t[0][1:]), (-1, 0, 0, -1, 600, 490))
            else: q = s.lines(re.findall(r'[A-Z]|-?\d+(?:\.\d+)?', ' '.join(t)), w)
            if cut:
                b = Path(); rect(b, -400, cut[0], 1000, cut[1]); q = op(q, b, PathOp.INTERSECTION)
            out = op(out, q, PathOp.UNION)
        return out
    def lines(s, t, w):
        line, full = Path(), Path()
        i, x, y, cmd, k, into = 0, 0.0, 0.0, None, s.k, line
        def num():
            nonlocal i
            i += 1; return float(t[i - 1])
        open_ = False
        while i < len(t):
            if t[i].isalpha(): cmd = t[i]; i += 1
            if cmd == 'M': x, y = num(), num(); into = line; into.moveTo(x, y); cmd = 'L'
            elif cmd == 'P': x, y = num(), num(); into = full; into.moveTo(x, y); cmd = 'L'
            elif cmd == 'L': x, y = num(), num(); into.lineTo(x, y)
            elif cmd == 'H': x = num(); into.lineTo(x, y)
            elif cmd == 'V': y = num(); into.lineTo(x, y)
            elif cmd == 'C': a = [num() for _ in range(6)]; into.cubicTo(*a); x, y = a[4:]
            elif cmd in 'JG':
                a, b = num(), num()
                if cmd == 'J': into.cubicTo(x, y + (b - y) * k, a + (x - a) * (1 - k), b, a, b)
                else: into.cubicTo(x + (a - x) * k, y, a, b + (y - b) * (1 - k), a, b)
                x, y = a, b
            elif cmd == 'Z': into.close()
            elif cmd == 'O':
                a, b, c, d = num(), num(), num(), num(); mx, my = (a + c) / 2, (b + d) / 2
                line.moveTo(a, my)
                for q in ((a, my + (d - my) * k, mx + (a - mx) * (1 - k), d, mx, d), (mx + (c - mx) * k, d, c, my + (d - my) * (1 - k), c, my), (c, my + (b - my) * k, mx + (c - mx) * (1 - k), b, mx, b), (mx + (a - mx) * k, b, a, my + (b - my) * (1 - k), a, my)): line.cubicTo(*q)
                line.close()
            elif cmd == 'D':
                a, b, r = num(), num(), num() * (1 if w >= 70 or not s.round else 0.98); q = 0.5523
                full.moveTo(a - r, b)
                for e in ((a - r, b + r * q, a - r * q, b + r, a, b + r), (a + r * q, b + r, a + r, b + r * q, a + r, b), (a + r, b - r * q, a + r * q, b - r, a, b - r), (a - r * q, b - r, a - r, b - r * q, a - r, b)): full.cubicTo(*e)
                full.close()
            else: raise ValueError((cmd, t))
        if len(list(line)): line.stroke(w, LineCap.ROUND_CAP if s.round else LineCap.BUTT_CAP, LineJoin.ROUND_JOIN if s.round else LineJoin.MITER_JOIN, 3.0)
        line.convertConicsToQuads(0.5)
        for v, a in full: pass
        line.simplify(fix_winding=True, keep_starting_points=False); full.simplify(fix_winding=True, keep_starting_points=False)
        return op(line, full, PathOp.UNION)

def rect(p, x0, y0, x1, y1): p.moveTo(x0, y0); p.lineTo(x0, y1); p.lineTo(x1, y1); p.lineTo(x1, y0); p.close()
def moved(p, m):
    q = Path(); p.draw(TransformPen(q.getPen(), m)); q.simplify(fix_winding=True, keep_starting_points=False); return q
def bounds(p): b = p.bounds; return b
def glyph(p):
    q = Path(p); q.convertConicsToQuads(0.5); q.simplify(fix_winding=True, keep_starting_points=False)
    t = TTGlyphPen(None)
    from fontTools.pens.cu2quPen import Cu2QuPen
    q.draw(Cu2QuPen(t, 0.8, reverse_direction=False))
    return t.glyph()

def read(file):
    out = {}
    for l in open(os.path.join(HERE, file), encoding='utf8').read().split('\n'):
        if l: n, t = l.split(' ', 1); out[n] = t
    return out

class Cell(parts.Cell): pass

def lettered(name, signs, width, round_, k, capital):
    pen = Pen(signs, width, round_, k)
    g = {ord(n): pen.sign(n) for n in signs}
    g[32] = g[0xa0] = Path(); g[0xad] = g[0x2010] = g[0x2011] = g[ord('-')]
    marks = {n: pen.draw(t) for n, t in MARKS.items()}
    for c, like in ((0xb4, 'acute'), (0xa8, 'diaeresis'), (0xaf, 'macron'), (0xb8, 'cedilla'), (0x2c6, 'circumflex'), (0x2dc, 'tilde'), (0x2d8, 'breve'), (0x2d9, 'dot'), (0x2da, 'ring'), (0x2db, 'ogonek'), (0x2c7, 'caron'), (0x2dd, 'double')): g[c] = marks[like]
    two = {}
    low = 490 if name == 'terminal' else 450
    for c in parts.LATIN:
        s = parts.split(c)
        if c in g or not s: continue
        base, mark = g[ord(s[0])], s[1]
        top = base.bounds[3]
        dx, dy = 0, 0
        if mark == 'hook':
            if s[0] == 'd': base = moved(base, (0.84, 0, 0, 1, -10, 0))
            if s[0] in 'lt': base = moved(base, (0.9, 0, 0, 1, -40, 0))
            dx, dy = (0, 0) if s[0] != 'L' else (-60, -40)
        elif mark in ('cedilla', 'ogonek', 'comma'):
            if mark == 'ogonek' and s[0] in 'IiEe': dx = {'I': -40, 'i': 0, 'E': 0, 'e': -60}[s[0]]
        else:
            dy = max(top - low, 0) * (1 if top > 560 else 0)
            if top > 700: dy -= 20
            if s[0] in 'hl': dy = top - 540
            if s[0] == 'ȷ': dx = 60
        g[c] = op(base, moved(marks[mark], (1, 0, 0, 1, dx, dy)), PathOp.UNION)
        # Kept as the letter and the mark where they do not touch, which saves a third of the file.
        if mark not in ('cedilla', 'ogonek', 'hook') and g[c].area and abs(abs(g[c].area) - abs(base.area) - abs(marks[mark].area)) < 60 and g.get(ord(s[0])) is base: two[c] = (ord(s[0]), mark, round(dx), round(dy))
    cell = Cell(0, -260, 600, 940, width, width * 1.9, width * 0.72, width * 0.95, 36)
    for c in parts.BOXES:
        f = parts.frame(cell, c)
        if f:
            ps = []
            for rs in f:
                p = Path()
                for r in rs: q = Path(); rect(q, *r); p = op(p, q, PathOp.UNION) if len(rs) < 40 else p; (rect(p, *r) if len(rs) >= 40 else None)
                ps.append(p)
            g[c] = op(op(ps[0], ps[1], PathOp.DIFFERENCE), ps[2], PathOp.UNION)
        elif c < 0x2571:
            mx, my, R = 300, 340, 260
            right, down = c in (0x256d, 0x2570), c in (0x256d, 0x256e)
            p = Path(); ex, ey = (612 if right else -12), (-272 if down else 952); sx, sy = (1 if right else -1), (-1 if down else 1)
            p.moveTo(mx, ey); p.lineTo(mx, my + sy * R); p.cubicTo(mx, my + sy * R * 0.448, mx + sx * R * 0.448, my, mx + sx * R, my); p.lineTo(ex, my)
            p.stroke(width, LineCap.BUTT_CAP, LineJoin.MITER_JOIN, 4); p.simplify(fix_winding=True, keep_starting_points=False); g[c] = p
        else:
            p = Path()
            if c != 0x2572: p.moveTo(-20, -300); p.lineTo(620, 980)
            if c != 0x2571: p.moveTo(-20, 980); p.lineTo(620, -300)
            p.stroke(width, LineCap.BUTT_CAP, LineJoin.MITER_JOIN, 4); p.simplify(fix_winding=True, keep_starting_points=False)
            b = Path(); rect(b, -12, -272, 612, 952); g[c] = op(p, b, PathOp.INTERSECTION)
    glyphs, cmap = {'.notdef': glyph(g[0xfffd])}, {}
    for c in sorted(g):
        n = f'u{c:04x}'; cmap[c] = n
        if c not in two: glyphs[n] = glyph(g[c]); continue
        base, mark, dx, dy = two[c]
        glyphs.setdefault('mark_' + mark, glyph(marks[mark]))
        t = TTGlyphPen(dict.fromkeys(list(glyphs) + [f'u{base:04x}'])); t.addComponent(f'u{base:04x}', (1, 0, 0, 1, 0, 0)); t.addComponent('mark_' + mark, (1, 0, 0, 1, dx, dy)); glyphs[n] = t.glyph()
    return parts.font(name, 600, glyphs, cmap, 1000, 940, 260, None)

# Bars. a: top, b, c: right, d: foot, e, f: left, g: middle; fourteen has its middle in two halves, g and h, and i j k above, l m n below the middle.
SEVEN = {'0': 'abcdef', '1': 'bc', '2': 'abged', '3': 'abgcd', '4': 'fgbc', '5': 'afgcd', '6': 'afgedc', '7': 'abc', '8': 'abcdefg', '9': 'abcdfg', '-': 'g', '_': 'd', '=': 'gd', '°': 'abfg', "'": 'f', '"': 'fb', '?': 'abge', '[': 'adef', ']': 'abcd',
         'A': 'abcefg', 'B': 'cdefg', 'C': 'adef', 'D': 'bcdeg', 'E': 'adefg', 'F': 'aefg', 'G': 'acdef', 'H': 'bcefg', 'I': 'ef', 'J': 'bcde', 'K': 'acefg', 'L': 'def', 'M': 'aceg', 'N': 'ceg', 'O': 'abcdef', 'P': 'abefg', 'Q': 'abcfg', 'R': 'eg', 'S': 'acdfg', 'T': 'defg',
         'U': 'bcdef', 'V': 'cde', 'W': 'bdfg', 'X': 'bcefg', 'Y': 'bcdfg', 'Z': 'abdeg', 'c': 'deg', 'h': 'cefg', 'o': 'cdeg', 'u': 'cde', 'i': 'c'}
FOURTEEN = {'0': 'abcdefkl', '1': 'bck', '2': 'abghed', '3': 'abhcd', '4': 'fghbc', '5': 'afghcd', '6': 'afghedc', '7': 'akm', '8': 'abcdefgh', '9': 'abcdfgh', '-': 'gh', '_': 'd', '=': 'ghd', '+': 'ghjm', '*': 'ghijklmn', '/': 'kl', '\\': 'in', '|': 'jm', '<': 'kn', '>': 'il', '(': 'kn', ')': 'il', "'": 'j', '"': 'fj', '?': 'abhm', '!': 'bc', '$': 'afghcdjm', '%': 'fckl', '&': 'aijgedn', '#': 'bcdghjm', '@': 'abedfhj', '^': 'ln', '[': 'adef', ']': 'abcd', '°': 'abfgh', '{': 'gadij', '}': 'hadkn',
            'A': 'abcefgh', 'B': 'abcdhjm', 'C': 'adef', 'D': 'abcdjm', 'E': 'adefgh', 'F': 'aefg', 'G': 'acdefh', 'H': 'bcefgh', 'I': 'adjm', 'J': 'bcde', 'K': 'efgkn', 'L': 'def', 'M': 'bcefik', 'N': 'bcefin', 'O': 'abcdef', 'P': 'abefgh', 'Q': 'abcdefn', 'R': 'abefghn', 'S': 'acdfgh', 'T': 'ajm',
            'U': 'bcdef', 'V': 'efkl', 'W': 'bcefln', 'X': 'ikln', 'Y': 'ikm', 'Z': 'adkl'}

def bars(name, table, more):
    wide, high, t, gap, lean = (500, 720, 74, 8, 0.10) if more else (440, 720, 86, 9, 0.10)
    h = t / 2; L, R, X = h, wide - h, wide / 2; B, M, T = h, high / 2, high - h
    def across(x0, x1, y): x0 += gap; x1 -= gap; return [(x0, y), (x0 + h, y + h), (x1 - h, y + h), (x1, y), (x1 - h, y - h), (x0 + h, y - h)]
    def upright(x, y0, y1): y0 += gap; y1 -= gap; return [(x, y0), (x - h, y0 + h), (x - h, y1 - h), (x, y1), (x + h, y1 - h), (x + h, y0 + h)]
    def slant(x0, x1, y0, y1):
        # From one corner of a quarter to the other, cut off level at its ends.
        s = 1 if x1 > x0 else -1; w = t * 1.15; e = gap + 2
        x0 += s * (h + e); x1 -= s * (h + e); y0 += h + e; y1 -= h + e
        return [(x0, y0), (x0, y0 + w), (x1 - s * w * 0.42, y1), (x1, y1), (x1, y1 - w), (x0 + s * w * 0.42, y0)]
    S = {'a': across(L, R, T), 'd': across(L, R, B), 'b': upright(R, M, T), 'c': upright(R, B, M), 'f': upright(L, M, T), 'e': upright(L, B, M)}
    if more: S |= {'g': across(L, X, M), 'h': across(X, R, M), 'j': upright(X, M, T), 'm': upright(X, B, M), 'i': slant(X, L, M, T), 'k': slant(X, R, M, T), 'n': slant(R, X, B, M), 'l': slant(L, X, B, M)}
    else: S['g'] = across(L, R, M)
    left = 60 if more else 90
    def shape(on):
        p = TTGlyphPen(None)
        for k in sorted(on):
            q = [(round(left + x + y * lean), round(y)) for x, y in S[k]]
            if sum(q[i][0] * q[(i + 1) % len(q)][1] - q[(i + 1) % len(q)][0] * q[i][1] for i in range(len(q))) > 0: q.reverse()
            p.moveTo(q[0])
            for a in q[1:]: p.lineTo(a)
            p.closePath()
        return p.glyph()
    def dots(at, x):
        p = TTGlyphPen(None)
        for y in at:
            c = x + (y + h) * lean
            q = [(c - h, y), (c - h, y + t), (c + h, y + t), (c + h, y)]
            p.moveTo(q[0]); [p.lineTo(a) for a in q[1:]]; p.closePath()
        return p.glyph()
    glyphs = {'.notdef': shape(''), 'all': shape(S), 'space': shape('')}; cmap = {32: 'space', 0xa0: 'space', 0xe000: 'all'}
    for c, on in table.items(): n = f'u{ord(c):04x}'; glyphs[n] = shape(on); cmap[ord(c)] = n
    # A point shares the room behind its figure; a colon has a narrow place of its own.
    glyphs['point'] = dots([0], -30); glyphs['comma'] = dots([0], -30); glyphs['colon'] = dots([150, 480], 110); cmap |= {0x2e: 'point', 0x2c: 'comma', 0x3a: 'colon'}
    glyphs['middot'] = dots([M - h], 110); cmap[0xb7] = 'middot'
    for a, b in (('–', '-'), ('—', '-'), ('−', '-'), ('’', "'"), ('‘', "'"), ('“', '"'), ('”', '"'), ('×', 'X')):
        if ord(b) in cmap: cmap[ord(a)] = cmap[ord(b)]
    for c in range(ord('a'), ord('z') + 1):
        if c not in cmap: cmap[c] = cmap[c - 32]
    # Displays have no accents: such a letter is shown without.
    for c in parts.LATIN:
        b = {'Ø': 'O', 'ø': 'o', 'Đ': 'D', 'đ': 'd', 'Ł': 'L', 'ł': 'l', 'Ħ': 'H', 'ħ': 'h', 'ı': 'I', 'ß': 'S', 'Ŧ': 'T', 'ŧ': 't', 'ſ': 'S', 'ĸ': 'K', 'Ŋ': 'N', 'ŋ': 'n', 'ŀ': 'l', 'Ŀ': 'L', 'ŉ': 'n', 'Ð': 'D', 'ð': 'd'}.get(chr(c)) or unicodedata.normalize('NFD', chr(c))[0]
        if ord(b) in cmap and c not in cmap: cmap[c] = cmap[ord(b)]
    small = {'point': 60, 'comma': 60, 'colon': 270, 'middot': 270}
    return parts.font(name, lambda k: small.get(k, 640), glyphs, cmap, 1000, 760, 40, bytes([1, 2, 0, 1]))

def build(out):
    plain = read('terminal.txt')
    ink = {k: v for k, v in plain.items()} | read('typewriter.txt')
    made = [('terminal', lettered('terminal', plain, 80, False, 0.60, 680)), ('typewriter', lettered('typewriter', ink, 62, True, 0.56, 610)), ('seven', bars('seven', SEVEN, False)), ('fourteen', bars('fourteen', FOURTEEN, True))]
    for n, f in made: f.save(os.path.join(out, n + '.ttf'))
    return made
