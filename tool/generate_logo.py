"""توليد شعار ARSLAN SMART: حرف A معدني فضي مع توهج أزرق كهربائي وخطوط دوائر إلكترونية."""
import math
import random
from PIL import Image, ImageDraw, ImageFilter, ImageFont

S = 1024
FONT_PATH = "assets/fonts/Tajawal-ExtraBold.ttf"
NAVY_TOP = (10, 22, 51)
NAVY_BOTTOM = (5, 11, 30)
BLUE = (46, 123, 255)
BLUE_LIGHT = (99, 162, 255)
SILVER_TOP = (255, 255, 255)
SILVER_MID = (199, 208, 224)
SILVER_BOT = (140, 153, 176)


def radial_bg() -> Image.Image:
    img = Image.new("RGB", (S, S), NAVY_BOTTOM)
    px = img.load()
    cx, cy = S / 2, S * 0.42
    max_d = math.hypot(S * 0.72, S * 0.72)
    for y in range(S):
        for x in range(S):
            d = math.hypot(x - cx, y - cy) / max_d
            d = min(d, 1.0)
            t = d ** 1.25
            r = int(NAVY_TOP[0] * (1 - t) + NAVY_BOTTOM[0] * t)
            g = int(NAVY_TOP[1] * (1 - t) + NAVY_BOTTOM[1] * t)
            b = int(NAVY_TOP[2] * (1 - t) + NAVY_BOTTOM[2] * t)
            px[x, y] = (r, g, b)
    return img


def circuit_layer() -> Image.Image:
    layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer, "RGBA")
    random.seed(7)

    def path(start, steps, horizontal_first=True):
        x, y = start
        pts = [(x, y)]
        for i in range(steps):
            length = random.randint(40, 120)
            if (i % 2 == 0) == horizontal_first:
                x += length * random.choice([-1, 1])
            else:
                y += length * random.choice([-1, 1])
            x = max(30, min(S - 30, x))
            y = max(30, min(S - 30, y))
            pts.append((x, y))
        d.line(pts, fill=(*BLUE, 46), width=2, joint="curve")
        for px_, py_ in pts[1:]:
            d.ellipse((px_ - 5, py_ - 5, px_ + 5, py_ + 5),
                      outline=(*BLUE_LIGHT, 110), width=1)
            d.ellipse((px_ - 2, py_ - 2, px_ - 1, py_ - 1), fill=(*BLUE_LIGHT, 140))
        return pts

    # خطوط إلكترونية متناظرة في الزوايا
    for sx, sy in [(120, 140), (S - 120, 140), (120, S - 120), (S - 120, S - 120)]:
        path((sx, sy), 4, horizontal_first=True)
        path((sx, sy), 3, horizontal_first=False)

    # دوائر مدارية رقيقة
    for radius, alpha, width in [(300, 40, 2), (352, 26, 1), (408, 18, 1)]:
        box = (S / 2 - radius, S / 2 - radius, S / 2 + radius, S / 2 + radius)
        d.ellipse(box, outline=(*BLUE, alpha), width=width)

    # أقواس مضيئة على الحلقة
    for start_angle, end_angle in [(20, 70), (110, 150), (200, 250), (290, 340)]:
        d.arc((S / 2 - 300, S / 2 - 300, S / 2 + 300, S / 2 + 300),
              start_angle, end_angle, fill=(*BLUE_LIGHT, 120), width=3)
    return layer


def letter_alpha(size: int) -> Image.Image:
    font = ImageFont.truetype(FONT_PATH, int(size))
    mask = Image.new("L", (S, S), 0)
    d = ImageDraw.Draw(mask)
    bbox = d.textbbox((0, 0), "A", font=font)
    w = bbox[2] - bbox[0]
    h = bbox[3] - bbox[1]
    d.text(((S - w) / 2 - bbox[0], (S - h) / 2 - bbox[1] - S * 0.02),
           "A", fill=255, font=font)
    return mask


def silver_letter(mask: Image.Image) -> Image.Image:
    grad = Image.new("RGB", (S, S))
    d = ImageDraw.Draw(grad)
    top_y, bot_y = int(S * 0.30), int(S * 0.72)
    for y in range(S):
        if y <= top_y:
            c = SILVER_TOP
        elif y >= bot_y:
            c = SILVER_BOT
        else:
            t = (y - top_y) / (bot_y - top_y)
            if t < 0.5:
                k = t / 0.5
                c = tuple(int(SILVER_TOP[i] * (1 - k) + SILVER_MID[i] * k) for i in range(3))
            else:
                k = (t - 0.5) / 0.5
                c = tuple(int(SILVER_MID[i] * (1 - k) + SILVER_BOT[i] * k) for i in range(3))
        d.line([(0, y), (S, y)], fill=c)
    out = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    out.paste(grad, (0, 0), mask)
    return out


def build(with_background: bool = True) -> Image.Image:
    if with_background:
        base = radial_bg().convert("RGBA")
    else:
        base = Image.new("RGBA", (S, S), (0, 0, 0, 0))

    base = Image.alpha_composite(base, circuit_layer())

    mask = letter_alpha(int(S * 0.62))
    letter = silver_letter(mask)

    # توهج أزرق خلف الحرف
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    glow.paste((*BLUE, 255), (0, 0), mask)
    glow = glow.filter(ImageFilter.GaussianBlur(28))
    base = Image.alpha_composite(base, glow)

    # حد أزرق رفيع حول الحرف
    edge = mask.filter(ImageFilter.FIND_EDGES).filter(ImageFilter.GaussianBlur(1))
    edge_layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    edge_layer.paste((*BLUE_LIGHT, 200), (0, 0), edge)
    base = Image.alpha_composite(base, edge_layer)

    base = Image.alpha_composite(base, letter)

    # لمعة ضوئية علوية صغيرة
    shine = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(shine).ellipse(
        (S * 0.40, S * 0.24, S * 0.46, S * 0.34), fill=(255, 255, 255, 90)
    )
    shine = shine.filter(ImageFilter.GaussianBlur(14))
    base = Image.alpha_composite(base, shine)
    return base


if __name__ == "__main__":
    icon = build(True)
    icon.convert("RGB").save("assets/logo.png", "PNG")

    fg = build(False)
    # هامش أمان لأيقونة adaptive
    canvas = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    inner = fg.resize((int(S * 0.66), int(S * 0.66)), Image.LANCZOS)
    canvas.paste(inner, ((S - inner.width) // 2, (S - inner.height) // 2), inner)
    canvas.save("assets/logo_foreground.png", "PNG")

    splash = build(False).resize((640, 640), Image.LANCZOS)
    splash.save("assets/splash_logo.png", "PNG")
    print("logo generated", icon.size, fg.size)
