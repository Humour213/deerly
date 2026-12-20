# -*- coding: utf-8 -*-
"""Generate Deerly launcher icons (legacy mipmaps + adaptive-icon layers).

Art: diagonal jade -> deep forest gradient, soft top-left sheen, cream serif 「鹿」
(Source Han Serif Heavy). No text aside from the glyph, no scattered decorations.
Run:  python deerly/make-icons.py
"""
import math
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(ROOT, "android", "res")
# 鸿蒙工程的两处 media 目录：AppScope（应用图标）与 entry（Ability / 启动页图标）
HARMONY_MEDIA = [
    os.path.join(ROOT, "harmony", "AppScope", "resources", "base", "media"),
    os.path.join(ROOT, "harmony", "entry", "src", "main", "resources", "base", "media"),
]
FONT_PATH = r"C:\Windows\Fonts\Source Han Serif SC Heavy (TrueType).ttf"

# gradient stops: t -> (r, g, b)
STOPS = [
    (0.00, (58, 208, 160)),   # bright jade (top-left)
    (0.46, (17, 116, 86)),    # jade green
    (0.78, (9, 66, 50)),      # deep green
    (1.00, (5, 36, 28)),      # forest night (bottom-right)
]
CREAM = (255, 250, 240)

LEGACY = [("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)]
FG_ADAPTIVE = [("mdpi", 108), ("hdpi", 162), ("xhdpi", 216), ("xxhdpi", 324), ("xxxhdpi", 432)]


def lerp_color(t):
    for i in range(len(STOPS) - 1):
        t0, c0 = STOPS[i]
        t1, c1 = STOPS[i + 1]
        if t <= t1:
            k = (t - t0) / (t1 - t0)
            return tuple(int(round(c0[j] + (c1[j] - c0[j]) * k)) for j in range(3))
    return STOPS[-1][1]


def gradient_image(size):
    """Diagonal gradient, computed small then upscaled (smooth, fast)."""
    small = 192
    g = Image.new("RGB", (small, small))
    px = g.load()
    for y in range(small):
        for x in range(small):
            px[x, y] = lerp_color((x + y) / (2.0 * (small - 1)))
    return g.resize((size, size), Image.LANCZOS)


def sheen_layer(size):
    """Soft white highlight from the top-left corner + faint bottom vignette."""
    small = 192
    layer = Image.new("RGBA", (small, small), (0, 0, 0, 0))
    px = layer.load()
    for y in range(small):
        for x in range(small):
            nx, ny = x / (small - 1), y / (small - 1)
            d2 = (nx - 0.16) ** 2 + (ny - 0.08) ** 2
            a = 78 * math.exp(-d2 / 0.20)
            px[x, y] = (255, 255, 255, int(max(0, min(255, a))))
    layer = layer.resize((size, size), Image.BICUBIC)
    return layer


def draw_glyph(canvas_size, box_ratio, color=CREAM):
    """Returns an RGBA layer (canvas_size²) with 「鹿」 centred inside a box of box_ratio*canvas."""
    layer = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
    probe = ImageFont.truetype(FONT_PATH, 200)
    tmp = ImageDraw.Draw(Image.new("RGBA", (16, 16)))
    l, t, r, b = tmp.textbbox((0, 0), "鹿", font=probe)
    gw, gh = r - l, b - t
    target = box_ratio * canvas_size
    fsize = 200 * target / max(gw, gh)
    font = ImageFont.truetype(FONT_PATH, int(round(fsize)))
    l, t, r, b = ImageDraw.Draw(layer).textbbox((0, 0), "鹿", font=font)
    gw, gh = r - l, b - t
    ox = (canvas_size - gw) / 2.0 - l
    oy = (canvas_size - gh) / 2.0 - t

    # soft drop shadow
    sh = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
    ImageDraw.Draw(sh).text((ox, oy + canvas_size * 0.022), "鹿", font=font, fill=(0, 24, 18, 120))
    sh = sh.filter(ImageFilter.GaussianBlur(canvas_size * 0.02))
    layer.alpha_composite(sh)

    d = ImageDraw.Draw(layer)
    d.text((ox, oy), "鹿", font=font, fill=color + (255,))
    return layer


def rounded_mask(size, radius_ratio):
    ss = 2
    big = Image.new("L", (size * ss, size * ss), 0)
    ImageDraw.Draw(big).rounded_rectangle((0, 0, size * ss - 1, size * ss - 1), radius=int(size * ss * radius_ratio), fill=255)
    return big.resize((size, size), Image.LANCZOS)


def make_legacy(size):
    ss = 4
    n = size * ss
    img = gradient_image(n).convert("RGBA")
    img.alpha_composite(sheen_layer(n))
    img.alpha_composite(draw_glyph(n, 0.56))
    img = img.resize((size, size), Image.LANCZOS)
    img.putalpha(rounded_mask(size, 0.225))
    return img


def make_foreground(size):
    ss = 4
    n = size * ss
    layer = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    layer.alpha_composite(draw_glyph(n, 0.46))
    return layer.resize((size, size), Image.LANCZOS)


def make_harmony():
    """HarmonyOS 图标：分层图标（整幅渐变背景 + 透明前景「鹿」）与旧式圆角 app_icon。"""
    for d in HARMONY_MEDIA:
        os.makedirs(d, exist_ok=True)
        # 背景层：整幅渐变 + 柔和高光，形状裁切交给系统
        bg = gradient_image(1024).convert("RGBA")
        bg.alpha_composite(sheen_layer(1024))
        bg.convert("RGB").save(os.path.join(d, "background.webp"), "WEBP", quality=95)
        # 前景层：透明底 + 居中的「鹿」，留出安全边距给系统做视差与裁切
        fg = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
        fg.alpha_composite(draw_glyph(1024, 0.44))
        fg.save(os.path.join(d, "foreground.webp"), "WEBP", quality=95)
        # 方形圆角图标（备用 / 列表展示）
        make_legacy(512).save(os.path.join(d, "app_icon.webp"), "WEBP", quality=95)
    print("harmony layered icons written")


def main():
    for dens, px in LEGACY:
        d = os.path.join(RES, "mipmap-" + dens)
        os.makedirs(d, exist_ok=True)
        make_legacy(px).save(os.path.join(d, "ic_launcher.png"))
        print("legacy", dens, px)
    for dens, px in FG_ADAPTIVE:
        d = os.path.join(RES, "mipmap-" + dens)
        os.makedirs(d, exist_ok=True)
        make_foreground(px).save(os.path.join(d, "ic_launcher_fg.png"))
        print("foreground", dens, px)

    dr = os.path.join(RES, "drawable")
    os.makedirs(dr, exist_ok=True)
    with open(os.path.join(dr, "ic_launcher_bg.xml"), "w", encoding="utf-8", newline="\n") as f:
        f.write('''<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <gradient
        android:angle="315"
        android:startColor="#3AD0A0"
        android:centerColor="#117456"
        android:endColor="#05241C"
        android:type="linear"/>
</shape>
''')
    anydpi = os.path.join(RES, "mipmap-anydpi-v26")
    os.makedirs(anydpi, exist_ok=True)
    for name in ("ic_launcher.xml", "ic_launcher_round.xml"):
        with open(os.path.join(anydpi, name), "w", encoding="utf-8", newline="\n") as f:
            f.write('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_bg"/>
    <foreground android:drawable="@mipmap/ic_launcher_fg"/>
</adaptive-icon>
''')
    print("adaptive xml + background written")
    make_harmony()


if __name__ == "__main__":
    main()
