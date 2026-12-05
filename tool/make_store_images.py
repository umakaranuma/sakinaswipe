"""Builds the Google Play graphics from screenshots of the app.

    pip install -r tool/requirements.txt
    python tool/make_store_images.py

Reads the captures in store/play/raw (1080 x 2400, taken on an emulator) and
writes, in store/play:

    phone/*.png          five 1080 x 1920 (9:16) screenshots with headlines
    feature_graphic.png  1024 x 500
    icon_512.png         the Play Store icon, copied from tool/brand
"""

import shutil
from dataclasses import dataclass

from PIL import Image, ImageDraw, ImageFilter, ImageFont

from make_icons import MASTER, ROOT, read_master, render

STORE = ROOT / "store" / "play"
RAW = STORE / "raw"
FONTS = ROOT / "assets" / "fonts" / "lato"

CREAM = "#F1EBDD"
EMERALD = "#1B4332"
EMERALD_LIGHT = "#22533E"
EMERALD_DEEP = "#0F2A1E"
GOLD = "#B68D40"
GOLD_LIGHT = "#E3C887"
IVORY = "#FBF8F0"
BEZEL = "#0B1711"

SCREENSHOT = (1080, 1920)
FEATURE = (1024, 500)

# Everything is drawn this many times larger and scaled down, for smooth edges.
SCALE = 2


@dataclass(frozen=True)
class Slide:
    capture: str
    headline: str
    caption: str
    # Where the words go; the phone takes the other end and runs off the edge.
    words_on_top: bool


SLIDES = [
    Slide("feed", "Daily Duas,\nOne Swipe Away", "Arabic, transliteration and English", True),
    Slide("quran", "Read the\nWhole Quran", "114 surahs in Arabic and English", False),
    Slide("duas", "A Dua for\nEvery Moment", "132 chapters of Hisn al-Muslim", True),
    Slide("prayers", "Keep Your\nPrayers on Track", "Your times, reminders and daily ticks", False),
    Slide("share", "Share What\nTouches You", "Send it as an image or as text", True),
]


def px(value):
    return round(value * SCALE)


def font(weight, size):
    return ImageFont.truetype(str(FONTS / f"Lato-{weight}.ttf"), px(size))


def rounded_mask(size, radius):
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, size[0] - 1, size[1] - 1), radius, fill=255)
    return mask


def watermark(canvas, shapes, size, position, alpha):
    """A large, faint brand mark."""
    colour = (255, 255, 255, alpha)
    mark = render(shapes, px(size), 1, colours={name: colour for name in shapes}, background=None)
    canvas.alpha_composite(mark, (px(position[0]), px(position[1])))


def phone(capture, screen_width):
    """The capture inside a plain phone body."""
    shot = Image.open(RAW / f"{capture}.png").convert("RGBA")
    width = px(screen_width)
    height = round(width * shot.height / shot.width)
    shot = shot.resize((width, height), Image.LANCZOS)

    # The body keeps its proportions at any size.
    rim, edge, radius = (px(screen_width * share) for share in (0.0066, 0.024, 0.079))
    body = Image.new("RGBA", (width + 2 * edge, height + 2 * edge), (0, 0, 0, 0))
    draw = ImageDraw.Draw(body)
    draw.rounded_rectangle((0, 0, body.width - 1, body.height - 1), radius + edge, fill=GOLD)
    draw.rounded_rectangle(
        (rim, rim, body.width - 1 - rim, body.height - 1 - rim), radius + edge - rim, fill=BEZEL
    )
    body.paste(shot, (edge, edge), rounded_mask(shot.size, radius))

    # The front camera, in the empty middle of the status bar.
    middle, top, dot = body.width // 2, edge + px(screen_width * 0.047), px(screen_width * 0.016)
    draw.ellipse((middle - dot, top - dot, middle + dot, top + dot), fill=BEZEL)
    return body


def place(canvas, body, left, top):
    """Puts a phone on the canvas above a soft shadow. Either may overhang."""
    pad = px(80)
    shadow = Image.new("RGBA", (body.width + 2 * pad, body.height + 2 * pad), (0, 0, 0, 0))
    shadow.paste((0, 0, 0, 110), (pad, pad), body.getchannel("A"))
    shadow = shadow.filter(ImageFilter.GaussianBlur(px(26)))
    for layer, x, y in ((shadow, left - pad, top - pad + px(24)), (body, left, top)):
        # alpha_composite accepts no negative offsets; crop instead.
        visible = layer.crop((max(-x, 0), max(-y, 0), layer.width, layer.height))
        canvas.alpha_composite(visible, (max(x, 0), max(y, 0)))


def centred_lines(draw, lines, face, fill, top, line_height):
    for index, line in enumerate(lines):
        width = draw.textlength(line, font=face)
        assert width <= px(SCREENSHOT[0] - 80), f"Too wide: {line}"
        draw.text(((px(SCREENSHOT[0]) - width) / 2, px(top + index * line_height)), line, font=face, fill=fill)


def screenshot(slide, shapes):
    width, height = SCREENSHOT
    canvas = Image.new("RGBA", (px(width), px(height)), CREAM)
    draw = ImageDraw.Draw(canvas)

    if slide.words_on_top:
        draw.rounded_rectangle((0, px(-120), px(width), px(900)), px(110), fill=EMERALD)
        watermark(canvas, shapes, 620, (650, 280), 14)
        words_top, screen_width = 120, 760
        phone_top = 545
    else:
        draw.rounded_rectangle((0, px(1060), px(width), px(height + 120)), px(110), fill=EMERALD)
        watermark(canvas, shapes, 620, (-190, 1330), 14)
        words_top, screen_width = 1480, 720
        phone_top = None

    body = phone(slide.capture, screen_width)
    top = px(phone_top) if phone_top is not None else px(1400) - body.height
    place(canvas, body, (canvas.width - body.width) // 2, top)

    draw = ImageDraw.Draw(canvas)
    centred_lines(draw, slide.headline.split("\n"), font("Bold", 90), IVORY, words_top, 108)
    centred_lines(draw, [slide.caption], font("Regular", 40), GOLD_LIGHT, words_top + 252, 0)
    return canvas.resize(SCREENSHOT, Image.LANCZOS).convert("RGB")


def gradient(size, start, end):
    """A diagonal blend from the top left to the bottom right."""
    ramp = Image.linear_gradient("L").rotate(45, expand=True)
    inset = ramp.width // 4
    ramp = ramp.crop((inset, inset, ramp.width - inset, ramp.height - inset)).resize(size)
    return Image.composite(Image.new("RGBA", size, end), Image.new("RGBA", size, start), ramp)


def feature_graphic(shapes):
    width, height = FEATURE
    canvas = gradient((px(width), px(height)), EMERALD_LIGHT, EMERALD_DEEP)
    watermark(canvas, shapes, 640, (430, -70), 12)

    for capture, left, top, angle in (("quran", 800, 120, -8), ("feed", 620, 55, -8)):
        body = phone(capture, 220).rotate(angle, Image.BICUBIC, expand=True)
        place(canvas, body, px(left), px(top))

    mark = render(shapes, px(104), 0.66, corner=0.5)
    canvas.alpha_composite(mark, (px(70), px(80)))

    draw = ImageDraw.Draw(canvas)
    draw.text((px(66), px(212)), "Sakina Swipe", font=font("Bold", 76), fill=IVORY)
    draw.rounded_rectangle((px(70), px(320), px(150), px(326)), px(3), fill=GOLD)
    draw.text((px(70), px(348)), "Duas  ·  Adhkar  ·  Quran", font=font("Regular", 32), fill=GOLD_LIGHT)
    return canvas.resize(FEATURE, Image.LANCZOS).convert("RGB")


def main():
    shapes, _ = read_master()
    folder = STORE / "phone"
    folder.mkdir(parents=True, exist_ok=True)
    for number, slide in enumerate(SLIDES, start=1):
        screenshot(slide, shapes).save(folder / f"{number:02}_{slide.capture}.png", optimize=True)
    feature_graphic(shapes).save(STORE / "feature_graphic.png", optimize=True)
    shutil.copyfile(MASTER.parent / "play_store_512.png", STORE / "icon_512.png")
    print("Store images written.")


if __name__ == "__main__":
    main()
