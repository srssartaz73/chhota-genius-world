"""Draws the Chiku launcher icon for every Android density."""
from PIL import Image, ImageDraw
import os
S = 1024
im = Image.new('RGBA', (S, S))
d = ImageDraw.Draw(im)
for y in range(S):
    t = y / S
    d.line([(0, y), (S, y)], fill=(int(142 - 68 * t), int(45 - 45 * t + 0), int(226 - 2 * t), 255))
body, dark, pink, ink = (157, 183, 224), (124, 152, 198), (247, 182, 200), (43, 45, 66)
def oval(cx, cy, w, h, c): d.ellipse([cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2], fill=c)
oval(512, 830, 560, 70, (0, 0, 0, 40))
for x in (.36, .64): d.rounded_rectangle([S*(x-.08), S*.70, S*(x+.08), S*.86], 50, fill=dark)
oval(512, 680, 620, 400, body)
for side in (-1, 1):
    oval(512 + side * 300, 400, 340, 380, body); oval(512 + side * 320, 400, 220, 260, pink)
oval(512, 410, 500, 500, body)
d.polygon([(455, 500), (435, 660), (372, 720), (385, 772), (478, 728), (565, 500)], fill=(138, 165, 212), outline=(110, 136, 186), width=10)
oval(350, 490, 80, 80, (245, 159, 181)); oval(674, 490, 80, 80, (245, 159, 181))
for x in (420, 604):
    oval(x, 380, 92, 112, (255, 255, 255)); oval(x, 390, 56, 72, ink); oval(x + 12, 368, 24, 24, (255, 255, 255))
d.arc([452, 500, 572, 560], 20, 160, fill=ink, width=14)
sizes = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}
base = os.path.join(os.path.dirname(__file__), '..', 'android', 'app', 'src', 'main', 'res')
for k, v in sizes.items():
    im.resize((v, v), Image.LANCZOS).save(os.path.join(base, f'mipmap-{k}', 'ic_launcher.png'))

