#!/usr/bin/env python3
"""スロット収支帳 アプリアイコン生成
- 1024 マスター (Playストア用)
- 旧式 ic_launcher.png (角丸スクエア, 各density)
- アダプティブ用 ic_launcher_foreground.png (透過, 各density)
"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os

S = 1024
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
POS = (69, 245, 143)   # 出玉グリーン
NEG = (255, 92, 108)   # 赤LED
AMB = (255, 179, 71)   # アンバー
BG1 = (12, 14, 18)
BG2 = (24, 30, 40)

def glyph_layer(size, scale=1.0):
    """赤7 + 緑+ のグリフ(グロー付き)を透過レイヤーで返す"""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    f7 = ImageFont.truetype(FONT, int(size * 0.62 * scale))
    fp = ImageFont.truetype(FONT, int(size * 0.30 * scale))

    # 配置計算
    b7 = d.textbbox((0, 0), "7", font=f7)
    w7, h7 = b7[2] - b7[0], b7[3] - b7[1]
    x7 = int(size * 0.46) - w7 // 2 - b7[0]
    y7 = int(size * 0.54) - h7 // 2 - b7[1]
    bp = d.textbbox((0, 0), "+", font=fp)
    wp, hp = bp[2] - bp[0], bp[3] - bp[1]
    xp = int(size * 0.72) - wp // 2 - bp[0]
    yp = int(size * 0.27) - hp // 2 - bp[1]

    # グロー
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.text((x7, y7), "7", font=f7, fill=NEG + (255,))
    gd.text((xp, yp), "+", font=fp, fill=POS + (255,))
    glow = glow.filter(ImageFilter.GaussianBlur(size * 0.035))
    for _ in range(3):
        img.alpha_composite(glow)
    # 本体
    d.text((x7, y7), "7", font=f7, fill=NEG + (255,))
    d.text((xp, yp), "+", font=fp, fill=POS + (255,))
    # アンバーの下線(カウンターライン)
    lw = int(size * 0.30)
    ly = int(size * 0.84)
    d.rounded_rectangle([size // 2 - lw // 2, ly, size // 2 + lw // 2, ly + int(size * 0.022)],
                        radius=int(size * 0.011), fill=AMB + (230,))
    return img

def legacy_icon(size_master=S):
    """角丸スクエアの旧式アイコン"""
    img = Image.new("RGBA", (size_master, size_master), (0, 0, 0, 0))
    # 縦グラデ背景
    bg = Image.new("RGBA", (size_master, size_master))
    for y in range(size_master):
        t = y / size_master
        c = tuple(int(BG1[i] + (BG2[i] - BG1[i]) * t) for i in range(3))
        ImageDraw.Draw(bg).line([(0, y), (size_master, y)], fill=c + (255,))
    # スキャンライン
    sl = ImageDraw.Draw(bg)
    for y in range(0, size_master, 12):
        sl.line([(0, y), (size_master, y)], fill=(255, 255, 255, 6))
    # 角丸マスク
    mask = Image.new("L", (size_master, size_master), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size_master, size_master],
                                           radius=int(size_master * 0.18), fill=255)
    img.paste(bg, (0, 0), mask)
    # 枠線
    ImageDraw.Draw(img).rounded_rectangle([3, 3, size_master - 4, size_master - 4],
                                          radius=int(size_master * 0.18),
                                          outline=(60, 70, 88, 255), width=6)
    img.alpha_composite(glyph_layer(size_master, scale=1.0))
    return img

def foreground_icon(size_master=S):
    """アダプティブ用前景(透過, セーフゾーン中央66%に収める)"""
    img = Image.new("RGBA", (size_master, size_master), (0, 0, 0, 0))
    g = glyph_layer(size_master, scale=0.92)
    g = g.resize((int(size_master * 0.62), int(size_master * 0.62)), Image.LANCZOS)
    off = (size_master - g.width) // 2
    img.alpha_composite(g, (off, off))
    return img

out_res = "/home/claude/slot_ledger/android_overlay/app/src/main/res"
densities = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
fg_densities = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}

master = legacy_icon()
master.save("/home/claude/slot_ledger/icon/icon_1024.png")
fg_master = foreground_icon()

for d, px in densities.items():
    p = f"{out_res}/mipmap-{d}"
    os.makedirs(p, exist_ok=True)
    master.resize((px, px), Image.LANCZOS).save(f"{p}/ic_launcher.png")
for d, px in fg_densities.items():
    p = f"{out_res}/mipmap-{d}"
    fg_master.resize((px, px), Image.LANCZOS).save(f"{p}/ic_launcher_foreground.png")

# プレビュー用
master.resize((192, 192), Image.LANCZOS).save("/home/claude/slot_ledger/icon/preview.png")
print("icons generated")
