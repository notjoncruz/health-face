import io
from pathlib import Path

import resvg_py
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
SOURCES = ROOT / "tools" / "fonts"
OUT = ROOT / "resources" / "fonts"
SHEET_WIDTH = 512
FIRST_ICON = ord("A")
DIGITS = "0123456789"
EVEN_DIGITS = {"rate", "value", "label", "small"}
ASCII = "".join(chr(c) for c in range(32, 127)) + "°"

TEXT_FONTS = {
    "time": ("SemiBold", 115, DIGITS + ":"),
    "time_resting": ("Regular", 108, DIGITS + ":"),
    "rate": ("Medium", 33, DIGITS + "-"),
    "value": ("Medium", 29, DIGITS + ",%+-°O"),
    "label": ("Regular", 25, ASCII),
    "small": ("Regular", 21, DIGITS + " -rest"),
}

CLOUD = "M8.2 20.5a4.3 4.3 0 0 1-.3-8.6 5.8 5.8 0 0 1 11 1.4 3.7 3.7 0 0 1-.5 7.2z"
HIGH_CLOUD = "M7 14.5a4.3 4.3 0 0 1-.3-8.6 5.8 5.8 0 0 1 11 1.4 3.7 3.7 0 0 1-.5 7.2z"
STROKE = 'fill="none" stroke="#fff" stroke-linecap="round" stroke-linejoin="round"'

ICONS = {
    "STEPS": (27, '<ellipse cx="7.4" cy="7.4" rx="3.5" ry="5.2"/><ellipse cx="8" cy="16" rx="2.4" ry="2.6"/><ellipse cx="16.6" cy="11.4" rx="3.5" ry="5.2"/><ellipse cx="16" cy="20" rx="2.4" ry="2.6"/>'),
    "BODY": (27, '<circle cx="12" cy="6" r="3.8"/><path d="M5 21.5v-3.2a7 7 0 0 1 14 0v3.2z"/>'),
    "STRESS": (27, f'<path d="M2 13h4l2.5-7 4.5 13 3.5-9 1.5 3h4" {STROKE} stroke-width="2.4"/>'),
    "BATTERY": (27, f'<rect x="1.5" y="6.5" width="18" height="11" rx="2.5" {STROKE} stroke-width="2"/><rect x="20.8" y="9.8" width="2" height="4.4" rx="1"/>'),
    "MOON": (26, '<path d="M20.5 14.8A9 9 0 0 1 9.2 3.5a9 9 0 1 0 11.3 11.3z"/>'),
    "HEART": (26, '<path d="M12 20.8C5 15.4 2.4 12.2 2.4 8.6A4.9 4.9 0 0 1 12 6.7a4.9 4.9 0 0 1 9.6 1.9c0 3.6-2.6 6.8-9.6 12.2z"/>'),
    "CALENDAR": (23, f'<rect x="3" y="4.5" width="18" height="16.5" rx="2.5" {STROKE} stroke-width="2.2"/><path d="M3.5 10h17M8 2v4M16 2v4" {STROKE} stroke-width="2.2"/>'),
    "SUN": (33, f'<circle cx="12" cy="12" r="4.8"/><path d="M12 2v2.6M12 19.4V22M2 12h2.6M19.4 12H22M4.9 4.9l1.9 1.9M17.2 17.2l1.9 1.9M4.9 19.1l1.9-1.9M17.2 6.8l1.9-1.9" {STROKE} stroke-width="2.2"/>'),
    "SUN_BEHIND_CLOUD": (33, f'<circle cx="8.6" cy="8.6" r="4.8"/><path d="{CLOUD}" fill="#000" stroke="#000" stroke-width="2"/>'),
    "CLOUD_OVER_SUN": (33, f'<path d="{CLOUD}"/>'),
    "CLOUD": (33, f'<path d="{HIGH_CLOUD}" transform="translate(0 3)"/>'),
    "RAIN_CLOUD": (33, f'<path d="{HIGH_CLOUD}"/>'),
    "RAIN": (33, f'<path d="M8 17.5l-1 3.5M12.5 17.5l-1 3.5M17 17.5l-1 3.5" {STROKE} stroke-width="2.2"/>'),
    "SNOW": (33, '<circle cx="7.5" cy="18.8" r="1.5"/><circle cx="12.2" cy="20.8" r="1.5"/><circle cx="16.9" cy="18.8" r="1.5"/>'),
    "LIGHTNING": (33, '<path d="M13 15.5 8.5 20h3l-1 3.500 5-5h-3l1.500-3z"/>'),
    "FOG": (33, f'<path d="M4 7h16M3 12h18M5 17h14" {STROKE} stroke-width="2.4"/>'),
    "WIND": (33, f'<path d="M3 9h11.5a3 3 0 1 0-2.8-4M3 13.5h16a2.8 2.8 0 1 1-2.6 3.8M3 18h8.500a2.3 2.3 0 1 1-2.1 3.1" {STROKE} stroke-width="2.3"/>'),
}


def pack(glyphs):
    x = y = row = 0
    placed = []
    for glyph in glyphs:
        w, h = glyph["image"].size
        if x + w > SHEET_WIDTH:
            x, y, row = 0, y + row + 1, 0
        placed.append((x, y))
        x, row = x + w + 1, max(row, h)
    sheet = Image.new("L", (SHEET_WIDTH, y + row), 0)
    for glyph, spot in zip(glyphs, placed):
        sheet.paste(glyph["image"], spot)
        glyph["x"], glyph["y"] = spot
    return sheet


def write(name, size, line_height, base, glyphs):
    sheet = pack(glyphs)
    sheet.save(OUT / f"{name}.png")
    lines = [
        f'info face="{name}" size={size} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
        f"common lineHeight={line_height} base={base} scaleW={sheet.width} scaleH={sheet.height} pages=1 packed=0 alphaChnl=0 redChnl=0 greenChnl=0 blueChnl=0",
        f'page id=0 file="{name}.png"',
        f"chars count={len(glyphs)}",
    ]
    for g in glyphs:
        w, h = g["image"].size
        lines.append(f'char id={g["id"]} x={g["x"]} y={g["y"]} width={w} height={h} xoffset={g["dx"]} yoffset={g["dy"]} xadvance={g["advance"]} page=0 chnl=15')
    (OUT / f"{name}.fnt").write_text("\n".join(lines) + "\n")


def text_font(name, weight, size, characters):
    font = ImageFont.truetype(str(SOURCES / f"SairaSemiCondensed-{weight}.ttf"), size)
    ascent, descent = font.getmetrics()
    digit_width = max(round(font.getlength(d)) for d in DIGITS)
    glyphs = []
    for character in characters:
        natural = round(font.getlength(character))
        advance = digit_width if name in EVEN_DIGITS and character in DIGITS else natural
        shift = (advance - natural) // 2
        left, top, right, bottom = font.getbbox(character)
        image = Image.new("L", (max(1, right - left), max(1, bottom - top)), 0)
        ImageDraw.Draw(image).text((-left, -top), character, font=font, fill=255)
        glyphs.append({"id": ord(character), "image": image, "dx": left + shift, "dy": top, "advance": advance})
    write(name, size, ascent + descent, ascent, glyphs)


def rasterize(size, body):
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="{size}" height="{size}"><rect width="24" height="24" fill="#000"/><g fill="#fff">{body}</g></svg>'
    return Image.open(io.BytesIO(bytes(resvg_py.svg_to_bytes(svg_string=svg)))).convert("L")


def icon_font():
    glyphs = [
        {"id": FIRST_ICON + index, "image": rasterize(size, body), "dx": 0, "dy": 0, "advance": size}
        for index, (size, body) in enumerate(ICONS.values())
    ]
    write("icons", 33, 33, 33, glyphs)
    constants = [f'    const {name} = "{chr(FIRST_ICON + index)}";' for index, name in enumerate(ICONS)]
    (ROOT / "source" / "Glyph.mc").write_text("\n".join(["module Glyph {", *constants, "}", ""]))


def launcher_icon():
    image = Image.new("RGB", (240, 240), "#000")
    draw = ImageDraw.Draw(image)
    for start, color in ((187, "#4FD0B0"), (125, "#F6B73C"), (305, "#5BB8F0"), (7, "#8FD16A")):
        draw.arc((14, 14, 226, 226), start, start + 48, fill=color, width=26)
    heart = rasterize(110, ICONS["HEART"][1])
    image.paste(Image.new("RGB", heart.size, "#FF6B62"), (65, 68), heart)
    image.resize((60, 60), Image.LANCZOS).save(ROOT / "resources" / "drawables" / "launcher_icon.png")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (weight, size, characters) in TEXT_FONTS.items():
        text_font(name, weight, size, characters)
    icon_font()
    launcher_icon()


if __name__ == "__main__":
    main()
