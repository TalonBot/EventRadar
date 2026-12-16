"""Iz dejanskih materialov aplikacije izvozimo barvni katalog in pregledni kolaž.

Zagon: python scripts/izvozi-palete.py (za PNG potrebuje Pillow).
Slikovnih referenc ne spreminja; generira nove diagrame iz HEX žetonov.
"""

import colorsys
import html
import json
import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "vault/palete"
SOURCE = ROOT / "app/lib/src/appearance.dart"
THEMES = (
    ("violet", "Glass Purple", "Lavanda, dimno modra in mehka sliva"),
    ("sunset", "Sunset", "Marelica, korala in večerna vijolična"),
    ("viceCity", "Vice City", "Turkizna, pastelno rožnata in lila"),
    ("monochrome", "Monochrome", "Mirna lestvica grafita in srebrne"),
)


def roof_color(hex_color):
    rgb = tuple(int(hex_color[index:index + 2], 16) / 255 for index in (1, 3, 5))
    hue, lightness, saturation = colorsys.rgb_to_hls(*rgb)
    rgb = colorsys.hls_to_rgb(hue, max(.15, min(.8, lightness - .12)), saturation)
    return "#" + "".join(f"{int(value * 255 + .5):02x}" for value in rgb)


def main():
    source = SOURCE.read_text(encoding="utf-8")
    walls_source = source.split("List<String> get buildingWalls => switch (id) {", 1)[1].split("List<String> get buildingRoofs", 1)[0]
    walls = {
        name: re.findall(r"#[0-9a-fA-F]{6}", values)
        for name, values in re.findall(r"RadarThemeId\.(\w+)\s*=>\s*\[(.*?)\]", walls_source, re.S)
    }
    accent_source = source.split("Color get accent => switch (id) {", 1)[1].split("Color get background", 1)[0]
    accents = dict(re.findall(r"RadarThemeId\.(\w+)\s*=>\s*const Color\(0xFF([0-9A-Fa-f]{6})\)", accent_source))
    catalog = [dict(id=key, name=name, description=description, accent="#" + accents[key],
                    walls=walls[key], roofs=[roof_color(color) for color in walls[key]])
               for key, name, description in THEMES]
    if any(len(palette["walls"]) != 8 for palette in catalog):
        raise ValueError("Vsaka izvozna paleta mora imeti osem materialov.")
    OUTPUT.mkdir(parents=True, exist_ok=True)
    (OUTPUT / "palete.json").write_text(json.dumps(catalog, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    image = Image.new("RGB", (1440, 1100), "#0b0e16")
    draw = ImageDraw.Draw(image)
    font = str(ROOT / "app/assets/fonts/SpaceGrotesk.ttf")
    fonts = {size: ImageFont.truetype(font, size) for size in (12, 16, 18, 24, 30, 40)}
    svg = ['<svg xmlns="http://www.w3.org/2000/svg" width="1440" height="1100" viewBox="0 0 1440 1100">',
           '<rect width="1440" height="1100" fill="#0b0e16"/>']

    def text(x, y, value, size=18, color="#f0eef7"):
        draw.text((x, y), value, font=fonts[size], fill=color)
        svg.append(f'<text x="{x}" y="{y + size}" font-family="Segoe UI,Arial,sans-serif" font-size="{size}" fill="{color}">{html.escape(value)}</text>')

    def rect(x, y, width, height, color, radius=0):
        draw.rounded_rectangle((x, y, x + width, y + height), radius, fill=color)
        svg.append(f'<rect x="{x}" y="{y}" width="{width}" height="{height}" rx="{radius}" fill="{color}"/>')

    text(52, 35, "EVENTRADAR / MATERIAL PALETTES", 40)
    text(52, 95, "Osem usklajenih barv fasad na temo. Spodnji del vzorca prikazuje temnejšo streho.", 18, "#a4adbf")
    for index, palette in enumerate(catalog):
        x = 52 + (index % 2) * 682
        y = 164 + (index // 2) * 414
        rect(x, y, 654, 386, "#1c2230", 24)
        rect(x + 1, y + 1, 652, 384, "#131925", 23)
        rect(x + 28, y + 30, 8, 36, palette["accent"], 4)
        text(x + 51, y + 27, palette["name"], 30)
        text(x + 28, y + 83, palette["description"], 18, "#a4adbf")
        for slot, (wall, roof) in enumerate(zip(palette["walls"], palette["roofs"])):
            left = x + 28 + slot * 74
            rect(left, y + 131, 62, 151, wall, 10)
            rect(left, y + 237, 62, 45, roof, 10)
            rect(left, y + 237, 62, 12, roof)
            text(left + 1, y + 297, wall.upper(), 12, "#cbd2e0")
        text(x + 28, y + 340, "ID stavbe → stalna barva; brez spreminjanja pri premikanju.", 16, "#8e98ab")
    text(52, 1024, "Izvoz iz appearance.dart · Barva karakterja ostane ločena od teme.", 18, "#a4adbf")
    svg.append("</svg>")
    image.save(OUTPUT / "barvni-kolaz.png", optimize=True)
    (OUTPUT / "barvni-kolaz.svg").write_text("\n".join(svg) + "\n", encoding="utf-8")
    print("OK: vault/palete/barvni-kolaz.png, barvni-kolaz.svg in palete.json")


if __name__ == "__main__":
    main()
