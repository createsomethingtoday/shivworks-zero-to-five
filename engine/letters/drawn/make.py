"""Rebuilds the faces for screens from the drawings beside this file (needs fonttools and skia-pathops):

make.py          the files in engine/ui/packs, and engine/letters/pixels.blood for games that want the points themselves
make.py --sheet  build/letters/NAME.png as well, to look at every sign

Everything here was drawn for Bones, sign by sign; no other font was opened for it. A letter with an accent is put together from the letter and the mark."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import dots, lines
ROOT = os.path.join(HERE, '..', '..', '..')
if __name__ == '__main__':
    out = os.path.join(ROOT, 'engine', 'ui', 'packs')
    made = dots.build(out) + lines.build(out)
    for name, font in made: print(name, len(font.getGlyphOrder()), 'signs', os.path.getsize(os.path.join(out, name + '.ttf')), 'bytes')
    if '--sheet' in sys.argv:
        import sheet
        for name, _ in made: sheet.draw(os.path.join(out, name + '.ttf'), os.path.join(ROOT, 'build', 'letters', name + '.png'))
