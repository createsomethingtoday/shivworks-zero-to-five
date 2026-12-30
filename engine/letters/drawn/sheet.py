"""Pictures of the drawn faces, to look at: every sign, and lines of text at true sizes."""
import os
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont
WORDS = ['The quick brown fox jumps over the lazy dog. 0123456789', 'SPHINX OF BLACK QUARTZ, JUDGE MY VOW! (c) 1984-2026', 'Zażółć gęślą jaźń  Größe  Ærø  ¿Qué?  Çelik  Ħal  Žluťoučký kůň', 'if (a[i] != b->c) { return "x" + 0x1F; } // #42 @home $5 50%']
def draw(path, out):
    os.makedirs(os.path.dirname(out), exist_ok=True)
    f = TTFont(path); cs = [c for c in sorted(f.getBestCmap()) if c > 32]
    big = 48 if 'pixel' in path else 56; font = ImageFont.truetype(path, big)
    cols = 32; cw, ch = 46, 84; rows = (len(cs) + cols - 1) // cols
    im = Image.new('RGB', (cols * cw + 20, rows * ch + 330), (18, 20, 26)); d = ImageDraw.Draw(im)
    for i, c in enumerate(cs): d.text((10 + i % cols * cw, 10 + i // cols * ch), chr(c), font=font, fill=(235, 235, 225))
    y = rows * ch + 20
    for s in ((8, 16, 24) if 'pixel' in path else (13, 16, 22)):
        for w in WORDS: d.text((10, y), w, font=ImageFont.truetype(path, s), fill=(180, 240, 190)); y += round(s * 1.35)
        y += 8
    im.save(out)
