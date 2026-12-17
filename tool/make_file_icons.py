"""Draws the icons of the files Vaibe Piano opens, in the app icon's colours:
a page whose foot is the app's keys, a staff for a score, a sound wave for a
SoundFont, a piano roll for a MIDI file. Writes one 512 px PNG each into
packaging/file_icons, which `dart run feature_open_with:generate` turns into
every platform's icons (pubspec.yaml's feature_open_with: section). Needs
Pillow.

    python3 tool/make_file_icons.py && dart run feature_open_with:generate
"""

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
OUTPUT = ROOT / 'packaging/file_icons'

KINDS = ['score', 'soundfont', 'midi']

SCALE = 4
SIZE = 512 * SCALE

PAGE = (253, 247, 255)
PAGE_EDGE = (203, 196, 214)
FOLD = (226, 216, 247)
BAND_TOP = (78, 54, 138)
BAND_LOW = (54, 25, 114)
NOTE_TOP = (232, 222, 251)
NOTE_LOW = (180, 159, 231)
INK = (33, 0, 93)
LIT = (208, 188, 255)
KEY = (253, 247, 255)


def s(value):
    return value * SCALE


def page_mask(left, top, right, bottom, fold, radius):
    mask = Image.new('L', (SIZE, SIZE), 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle((left, top, right, bottom), radius, fill=255)
    draw.polygon([(right - fold, top - 1), (right + 1, top - 1),
                  (right + 1, top + fold)], fill=0)
    draw.rectangle((right - fold - radius, top - 1, right + 1, top + fold),
                   fill=0)
    draw.polygon([(left + radius, top), (right - fold, top),
                  (right, top + fold), (right, bottom - radius),
                  (left + radius, bottom - radius)], fill=255)
    draw.rounded_rectangle((left, top, right, bottom), radius,
                           fill=None, outline=None)
    return mask


def gradient(box, top_colour, low_colour):
    left, top, right, bottom = box
    image = Image.new('RGB', (right - left, bottom - top))
    draw = ImageDraw.Draw(image)

    for y in range(bottom - top):
        t = y / max(1, bottom - top - 1)
        colour = tuple(round(a + (b - a) * t)
                       for a, b in zip(top_colour, low_colour))
        draw.line((0, y, right - left, y), fill=colour)

    return image


def draw_icon(kind):
    left, top, right, bottom = s(80), s(16), s(432), s(496)
    fold = s(104)
    radius = s(36)
    image = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))

    shape = page_mask(left, top, right, bottom, fold, radius)

    shadow = Image.new('RGBA', (SIZE, SIZE), (24, 0, 64, 0))
    shadow.putalpha(shape.filter(ImageFilter.GaussianBlur(s(6))).point(
        lambda a: a * 70 // 255))
    image.alpha_composite(shadow, (0, s(6)))

    sheet = Image.new('RGBA', (SIZE, SIZE), PAGE + (255,))
    draw = ImageDraw.Draw(sheet)

    band_top = s(268) if kind == 'score' else s(120) if kind == 'midi' else s(150)
    keys_top = s(392)
    band = gradient((left, band_top, right, keys_top), BAND_TOP, BAND_LOW)
    sheet.paste(band, (left, band_top))

    white_count = 5
    width = (right - left) / white_count
    for i in range(white_count):
        x0 = left + i * width
        colour = LIT if i == 2 else KEY
        draw.rectangle((x0, keys_top, x0 + width, bottom), fill=colour)
        draw.line((x0, keys_top, x0, bottom), fill=INK, width=s(5))

    black_width = width * 0.56
    for i in (1, 2, 4):
        x = left + i * width
        draw.rounded_rectangle(
            (x - black_width / 2, keys_top - s(2), x + black_width / 2,
             keys_top + s(58)),
            s(6), fill=INK)

    def falling_note(cx, y0, y1):
        bar = gradient((0, 0, int(s(34)), int(y1 - y0)), NOTE_TOP, NOTE_LOW)
        mask = Image.new('L', bar.size, 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            (0, 0, bar.size[0] - 1, bar.size[1] - 1), s(10), fill=255)
        sheet.paste(bar, (int(cx - s(17)), int(y0)), mask)

    if kind == 'score':
        for line in range(5):
            y = s(92) + line * s(30)
            draw.line((left + s(40), y, right - s(40), y),
                      fill=(59, 47, 85), width=s(6))

        heads = [(s(190), s(197)), (s(300), s(167))]
        for cx, cy in heads:
            draw.ellipse((cx - s(30), cy - s(21), cx + s(30), cy + s(21)),
                         fill=BAND_TOP)
            draw.line((cx + s(26), cy, cx + s(26), cy - s(112)),
                      fill=BAND_TOP, width=s(10))
        draw.polygon([(s(212), s(85)), (s(331), s(55)), (s(331), s(85)),
                      (s(212), s(115))], fill=BAND_TOP)

        falling_note(left + 2.5 * width, band_top + s(26), keys_top - s(14))
    elif kind == 'midi':
        rows = 7
        row_height = (keys_top - band_top - s(36)) / rows
        bars = [(0.06, 0.34, 5), (0.40, 0.62, 3), (0.66, 0.94, 1),
                (0.18, 0.46, 2), (0.52, 0.80, 4), (0.10, 0.26, 6),
                (0.72, 0.90, 6)]
        width_inside = right - left - s(64)
        for start, end, row in bars:
            y0 = band_top + s(18) + row * row_height
            bar = gradient((0, 0, int(width_inside * (end - start)),
                            int(row_height * 0.72)), NOTE_TOP, NOTE_LOW)
            mask = Image.new('L', bar.size, 0)
            ImageDraw.Draw(mask).rounded_rectangle(
                (0, 0, bar.size[0] - 1, bar.size[1] - 1), s(8), fill=255)
            sheet.paste(bar, (int(left + s(32) + width_inside * start),
                              int(y0)), mask)
    else:
        points = []
        mid = band_top + (keys_top - band_top) * 0.5
        for step in range(161):
            t = step / 160
            x = left + s(36) + t * (right - left - s(72))
            envelope = math.sin(math.pi * t) ** 0.8
            y = mid - math.sin(t * math.pi * 6) * envelope * s(70)
            points.append((x, y))
        draw.line(points, fill=NOTE_TOP, width=s(16), joint='curve')

    image.paste(sheet, (0, 0), shape)

    draw = ImageDraw.Draw(image)
    draw.polygon([(right - fold, top), (right - fold, top + fold - s(16)),
                  (right - fold + s(16), top + fold), (right, top + fold)],
                 fill=FOLD)
    edge = shape.filter(ImageFilter.FIND_EDGES).point(
        lambda a: 255 if a > 40 else 0)
    outline = Image.new('RGBA', (SIZE, SIZE), PAGE_EDGE + (255,))
    image.paste(outline, (0, 0), edge.filter(ImageFilter.MaxFilter(5)))

    return image.resize((512, 512), Image.LANCZOS)


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)

    for kind in KINDS:
        draw_icon(kind).save(OUTPUT / f'{kind}.png')


if __name__ == '__main__':
    main()
