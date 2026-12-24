#!/usr/bin/env python3
"""Draws Mileward's icons from one gauge: run `python3 tool/icon.py`.

Writes the Android launcher icon (adaptive, themed, and PNGs for Android 7),
the notification icon and the iOS icons. Needs rsvg-convert and ImageMagick.
"""

import json
import math
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / 'android/app/src/main/res'
IOS = ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'

TOP, BOTTOM = '#5B8BBB', '#234B73'
# Like the welcome's dial: clockwise from the lower left, open at the bottom.
FROM, TURN = 135, 270


def dial(size, r, width, needle, rest, weight=1.0, drop=0.0):
    """An arc and a needle as (path, stroke width). Nothing else: separate
    ticks look like a spinner when small. [drop] lowers it, as the open bottom
    makes it look high."""
    x, y = size / 2, size / 2 + drop

    def at(far, turn):
        a = math.radians(FROM + TURN * turn)
        return f'{x + far * math.cos(a):.2f},{y + far * math.sin(a):.2f}'

    return [
        (f'M{at(r, 0)}A{r},{r} 0 1,1 {at(r, 1)}', width),
        (f'M{x:.2f},{y:.2f}L{at(needle, rest)}', width * weight),
    ]


# Android shows the middle 72 of 108 and may crop to a circle of 66.
ICON = dial(108, r=22, width=5, needle=13, rest=2 / 3, drop=2.5)
STATUS = dial(24, r=9, width=2.2, needle=5, rest=0.66, weight=1.2)


def vector(strokes, size, colour='#FFFFFFFF'):
    paths = ''.join(
        f'''
    <path
        android:pathData="{d}"
        android:strokeColor="{colour}"
        android:strokeWidth="{w:.2f}"
        android:strokeLineCap="round" />'''
        for d, w in strokes
    )
    return f'''<?xml version="1.0" encoding="utf-8"?>
<!-- Drawn by tool/icon.py -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="{size}dp"
    android:height="{size}dp"
    android:viewportWidth="{size}"
    android:viewportHeight="{size}">{paths}
</vector>
'''


BACKGROUND = f'''<?xml version="1.0" encoding="utf-8"?>
<!-- Drawn by tool/icon.py -->
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="315"
        android:startColor="{TOP}"
        android:endColor="{BOTTOM}" />
</shape>
'''

ADAPTIVE = '''<?xml version="1.0" encoding="utf-8"?>
<!-- Drawn by tool/icon.py -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
'''


def svg(circle):
    """The icon as a full square, or as a circle for old launchers."""
    ground = (
        '<circle cx="54" cy="54" r="34" fill="url(#g)"/>'
        if circle
        else '<rect width="108" height="108" fill="url(#g)"/>'
    )
    marks = ''.join(
        f'<path d="{d}" fill="none" stroke="#fff" '
        f'stroke-width="{w:.2f}" stroke-linecap="round"/>'
        for d, w in ICON
    )
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="18 18 72 72">'
        '<defs><linearGradient id="g" gradientUnits="userSpaceOnUse" '
        'x1="18" y1="18" x2="90" y2="90">'
        f'<stop offset="0" stop-color="{TOP}"/>'
        f'<stop offset="1" stop-color="{BOTTOM}"/></linearGradient></defs>'
        f'{ground}{marks}</svg>'
    )


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


def png(source, px, out, opaque=False):
    subprocess.run(['rsvg-convert', '-w', str(px), source, '-o', out], check=True)
    # The App Store refuses icons with an alpha channel.
    alpha = ['-alpha', 'off'] if opaque else []
    subprocess.run(['magick', out, *alpha, '-strip', out], check=True)


def main():
    write(RES / 'drawable/ic_launcher_background.xml', BACKGROUND)
    write(RES / 'drawable/ic_launcher_foreground.xml', vector(ICON, 108))
    write(RES / 'drawable/ic_stat_gauge.xml', vector(STATUS, 24))
    write(RES / 'mipmap-anydpi-v26/ic_launcher.xml', ADAPTIVE)

    with tempfile.TemporaryDirectory() as tmp:
        disc, square = Path(tmp) / 'disc.svg', Path(tmp) / 'square.svg'
        disc.write_text(svg(circle=True))
        square.write_text(svg(circle=False))
        for name, px in dict(mdpi=48, hdpi=72, xhdpi=96, xxhdpi=144, xxxhdpi=192).items():
            png(disc, px, RES / f'mipmap-{name}/ic_launcher.png')
        for image in json.loads((IOS / 'Contents.json').read_text())['images']:
            px = float(image['size'].split('x')[0]) * int(image['scale'][0])
            png(square, round(px), IOS / image['filename'], opaque=True)


if __name__ == '__main__':
    main()
