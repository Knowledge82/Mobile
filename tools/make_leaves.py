#!/usr/bin/env python3
"""Генерирует картинку с листвой для страницы входа diary_app (модуль 04).

Листва нарисована кодом, поэтому у картинки нет автора и лицензии, а результат всегда
одинаковый (фиксированное зерно). Что внутри:
  * ветки свисают сверху, листья сидят на веточках по очереди с двух сторон (как у живого растения);
  * у каждого листа: овальная форма с заострённым кончиком, плавный градиент цвета,
    затемнённые края, светлая изогнутая средняя жилка и боковые жилки;
  * мягкая тень под каждым листом и размытый задний план (глубина);
  * нижняя часть чистая и светлая: там стоит текст и кнопка.

Запуск (нужны Pillow и numpy):
    python3 tools/make_leaves.py [выходной_файл]
По умолчанию пишет mobileModule04/diary_app/assets/images/leaves.jpg.
"""
import math
import random
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = sys.argv[1] if len(sys.argv) > 1 else \
    "mobileModule04/diary_app/assets/images/leaves.jpg"
W, H = 1080, 1920
rnd = random.Random(7)  # фиксированное зерно

BG = (244, 248, 238)  # тот же светлый фон, что у Scaffold страницы входа

# (цвет у основания листа, цвет у кончика)
PALETTE = [
    ((88, 160, 70), (34, 106, 48)),
    ((120, 186, 84), (46, 128, 58)),
    ((150, 200, 90), (62, 140, 62)),
    ((70, 140, 66), (28, 92, 44)),
    ((176, 208, 98), (84, 156, 66)),
]
S = 3  # во сколько раз рисуем крупнее и потом уменьшаем (сглаживание краёв)


def lerp(a, b, t):
    return a + (b - a) * t


def leaf_tile(length, width, c_base, c_tip, bend):
    """Один лист, ось вдоль X: основание слева, кончик справа. Возвращает RGBA и y основания."""
    pad = 6
    tw = int(length + 2 * pad) * S
    th = int(width * 1.5 + 2 * pad + abs(bend)) * S
    cy = th / 2
    x0, ls, ws, bs = pad * S, length * S, width * S, bend * S

    xs = np.arange(tw)[None, :].astype(np.float32)
    ys = np.arange(th)[:, None].astype(np.float32)
    u = (xs - x0) / ls
    uc = np.clip(u, 0, 1)
    ym = cy + bs * uc * (1 - uc) * 4                       # изогнутая средняя линия
    hw = (ws / 2) * np.clip(np.sin(np.pi * uc ** 0.72), 0, 1) ** 0.9      # полуширина: овал, острый кончик
    v = ys - ym
    inside = (u > 0) & (u < 1) & (np.abs(v) < hw)
    e = np.clip(np.abs(v) / np.maximum(hw, 1e-6), 0, 1)    # 0 у жилки, 1 у края

    base = np.array(c_base, np.float32)
    tip = np.array(c_tip, np.float32)
    col = base[None, None, :] + (tip - base)[None, None, :] * uc[:, :, None]
    shade = 1.0 - 0.30 * e ** 2 + 0.07 * np.where(v < 0, 1.0, -1.0) * (1 - e)
    col = np.nan_to_num(col * shade[:, :, None])
    # светлая средняя жилка, тоньше к кончику
    rib = (np.abs(v) < (2.2 * S) * (1 - 0.75 * uc)) & inside
    col[rib] = col[rib] * 0.55 + np.array([235, 245, 200], np.float32) * 0.45

    img = Image.fromarray(np.clip(col, 0, 255).astype(np.uint8), "RGB")
    # боковые жилки: тонкие линии от средней к краю, наклон к кончику
    d = ImageDraw.Draw(img)
    for k in range(1, 7):
        uk = 0.10 + 0.125 * k
        xm = x0 + uk * ls
        ymk = cy + bs * uk * (1 - uk) * 4
        reach = (ws / 2) * max(0.0, math.sin(math.pi * min(1.0, uk + 0.12) ** 0.72)) ** 0.9 * 0.95
        for side in (-1, 1):
            ang = math.radians(52)
            xe = xm + math.cos(ang) * reach * 1.1
            ye = ymk + side * math.sin(ang) * reach
            d.line([(xm, ymk), (xe, ye)], fill=(216, 232, 168), width=max(1, int(S * 0.8)))

    mask = Image.fromarray((inside * 255).astype(np.uint8), "L")
    # жилки поверх листа не должны выходить за контур: берём маску
    rgba = img.convert("RGBA")
    rgba.putalpha(mask)
    # лёгкое смягчение жилок, чтобы они не были «проволокой»
    rgba = rgba.resize((tw // S, th // S), Image.LANCZOS)
    return rgba, th / S / 2, pad


def place_leaf(layer, px, py, direction_deg, length, width, colors, bend, shadow=True):
    """Кладёт лист на слой: основание в точке (px, py), кончик смотрит в сторону direction_deg."""
    tile, base_y, pad = leaf_tile(length, width, colors[0], colors[1], bend)
    r = int(length + 2 * pad + 4)
    sq = Image.new("RGBA", (2 * r, 2 * r), (0, 0, 0, 0))
    sq.paste(tile, (r - pad, int(r - base_y)))
    sq = sq.rotate(-direction_deg, resample=Image.BICUBIC)  # +X → вдоль направления
    if shadow:
        a = sq.split()[3].filter(ImageFilter.GaussianBlur(9))
        sh = Image.new("RGBA", sq.size, (20, 40, 20, 0))
        sh.putalpha(a.point(lambda p: int(p * 0.13)))
        layer.alpha_composite(sh, (int(px - r + 4), int(py - r + 8)))
    layer.alpha_composite(sq, (int(px - r), int(py - r)))


def bezier(p0, p1, p2, t):
    x = (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t ** 2 * p2[0]
    y = (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t ** 2 * p2[1]
    dx = 2 * (1 - t) * (p1[0] - p0[0]) + 2 * t * (p2[0] - p1[0])
    dy = 2 * (1 - t) * (p1[1] - p0[1]) + 2 * t * (p2[1] - p1[1])
    return x, y, math.degrees(math.atan2(dy, dx))


def branch(layer, p0, p1, p2, size, n_leaves, spread):
    """Ветка (кривая Безье) с листьями по очереди слева и справа и листом на конце."""
    stem = ImageDraw.Draw(layer)
    pts = [bezier(p0, p1, p2, i / 60)[:2] for i in range(61)]
    for i in range(60):
        wd = int(lerp(9, 3, i / 60))
        stem.line([pts[i], pts[i + 1]], fill=(96, 112, 58, 255), width=wd)
    side = rnd.choice((-1, 1))
    for i in range(n_leaves):
        t = 0.10 + 0.82 * i / max(1, n_leaves - 1)
        x, y, ang = bezier(p0, p1, p2, t)
        k = lerp(1.0, 0.62, t) * size * rnd.uniform(0.88, 1.12)
        side = -side
        direction = ang + side * rnd.uniform(*spread)
        place_leaf(layer, x, y, direction, 250 * k, 125 * k, rnd.choice(PALETTE),
                   bend=rnd.uniform(-22, 22) * k)
    x, y, ang = bezier(p0, p1, p2, 1.0)
    place_leaf(layer, x, y, ang + rnd.uniform(-12, 12), 215 * size * 0.62, 108 * size * 0.62,
               rnd.choice(PALETTE), bend=rnd.uniform(-14, 14))


def main():
    canvas = Image.new("RGBA", (W, H), BG + (255,))

    # --- задний план: крупные тёмные листья, размытые (глубина) ---
    back = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    for x, y, a in [(-30, 160, 40), (230, 40, 70), (520, 60, 110), (820, 30, 120),
                    (1110, 190, 145), (980, 330, 130), (60, 470, 35), (420, 330, 85)]:
        place_leaf(back, x, y, a, rnd.uniform(330, 400), rnd.uniform(170, 210),
                   ((52, 118, 58), (24, 84, 40)), bend=rnd.uniform(-25, 25), shadow=False)
    back = back.filter(ImageFilter.GaussianBlur(10))
    back.putalpha(back.split()[3].point(lambda p: int(p * 0.55)))  # полупрозрачный: фон мягче
    canvas.alpha_composite(back)

    # --- ветки (передний план) ---
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    branch(layer, (60, -40), (-70, 330), (160, 760), 1.00, 7, (38, 62))
    branch(layer, (330, -40), (440, 250), (300, 640), 0.92, 6, (40, 64))
    branch(layer, (590, -40), (480, 200), (640, 520), 0.88, 5, (40, 66))
    branch(layer, (830, -40), (950, 340), (780, 720), 1.00, 7, (38, 62))
    branch(layer, (1060, -40), (1170, 310), (980, 810), 0.95, 6, (38, 62))
    canvas.alpha_composite(layer)

    canvas.convert("RGB").save(OUT, quality=92, optimize=True)
    print("записано:", OUT)


if __name__ == "__main__":
    main()
