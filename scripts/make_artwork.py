#!/usr/bin/env python3
"""Genera los iconos y splash screens de DalePlay para Roku.

Filosofía visual: «Señal nocturna» — campo de tinta profunda, un foco ámbar
(la tecla de reproducción) y tipografía geométrica limpia. Todo se dibuja a 3x
y se reduce con LANCZOS para bordes nítidos.

Uso: python3 scripts/make_artwork.py
"""
from __future__ import annotations

import math
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
FONT_BOLD = os.path.join(HERE, "artwork", "Outfit-Bold.ttf")
OUT_DIR = os.path.abspath(os.path.join(HERE, "..", "images"))

INK_TOP = (14, 20, 32)
INK_BOTTOM = (6, 9, 15)
AMBER_TOP = (255, 214, 107)
AMBER_BOTTOM = (240, 158, 26)
AMBER = (245, 184, 65)
WHITE = (242, 245, 250)
MUTED = (138, 151, 168)


def gradient(size: tuple[int, int], top: tuple[int, int, int], bottom: tuple[int, int, int]) -> Image.Image:
    w, h = size
    base = Image.new("RGB", (1, h))
    px = base.load()
    for y in range(h):
        t = y / max(1, h - 1)
        px[0, y] = tuple(round(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
    return base.resize((w, h), Image.Resampling.BILINEAR)


def rounded_mask(size: tuple[int, int], radius: int) -> Image.Image:
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return mask


def draw_mark(scale: int, size: int) -> Image.Image:
    """Tecla de reproducción ámbar con su triángulo tinta, a `size` px lógicos."""
    s = size * scale
    layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    # Sombra/glow cálido
    glow = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    ImageDraw.Draw(glow).rounded_rectangle(
        [s * 0.10, s * 0.10, s * 0.90, s * 0.90], radius=int(s * 0.26), fill=(245, 160, 40, 150)
    )
    glow = glow.filter(ImageFilter.GaussianBlur(s * 0.13))
    layer.alpha_composite(glow)

    # Tecla con degradado ámbar
    tile = gradient((s, s), AMBER_TOP, AMBER_BOTTOM).convert("RGBA")
    radius = int(s * 0.23)
    mask = rounded_mask((s, s), radius)
    # Brillo sutil en el borde superior
    sheen = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    dsheen = ImageDraw.Draw(sheen)
    dsheen.rounded_rectangle(
        [s * 0.055, s * 0.055, s * 0.945, s * 0.945],
        radius=int(s * 0.19),
        outline=(255, 255, 255, 80),
        width=max(1, int(s * 0.012)),
    )
    tile.alpha_composite(sheen)
    layer.paste(tile, (0, 0), mask)

    # Triángulo play (ópticamente centrado a la derecha)
    cx, cy = s * 0.5, s * 0.5
    r = s * 0.24
    tri = [
        (cx - r * 0.82 + s * 0.03, cy - r * 1.02),
        (cx - r * 0.82 + s * 0.03, cy + r * 1.02),
        (cx + r * 1.16 + s * 0.03, cy),
    ]
    ImageDraw.Draw(layer).polygon(tri, fill=(11, 16, 24, 255))
    return layer


def draw_tracked_text(
    draw: ImageDraw.ImageDraw,
    text: str,
    font: ImageFont.FreeTypeFont,
    x_center: float,
    y: float,
    fill: tuple[int, int, int, int],
    tracking: float,
) -> None:
    widths = [draw.textlength(ch, font=font) for ch in text]
    total = sum(widths) + tracking * max(0, len(text) - 1)
    x = x_center - total / 2
    for ch, w in zip(text, widths):
        draw.text((x, y), ch, font=font, fill=fill)
        x += w + tracking


def wordmark(draw: ImageDraw.ImageDraw, font: ImageFont.FreeTypeFont, x_center: float, y: float, scale: int) -> None:
    parts = [("Dale", WHITE), ("Play", AMBER)]
    widths = [draw.textlength(t, font=font) for t, _ in parts]
    total = sum(widths)
    x = x_center - total / 2
    for (text, color), w in zip(parts, widths):
        draw.text((x, y), text, font=font, fill=color + (255,))
        x += w


def base_scene(w: int, h: int, scale: int) -> Image.Image:
    img = gradient((w * scale, h * scale), INK_TOP, INK_BOTTOM).convert("RGBA")
    # Halo ámbar muy tenue en el centro
    halo = Image.new("RGBA", (w * scale, h * scale), (0, 0, 0, 0))
    d = ImageDraw.Draw(halo)
    d.ellipse(
        [
            w * scale * 0.18,
            h * scale * 0.06,
            w * scale * 0.82,
            h * scale * 1.10,
        ],
        fill=(245, 170, 50, 26),
    )
    halo = halo.filter(ImageFilter.GaussianBlur(w * scale * 0.18))
    img.alpha_composite(halo)
    # Viñeta inferior
    vig = Image.new("RGBA", (w * scale, h * scale), (0, 0, 0, 0))
    dv = ImageDraw.Draw(vig)
    for i in range(h * scale):
        t = i / max(1, h * scale - 1)
        a = int(max(0.0, (t - 0.55) / 0.45) ** 1.6 * 90)
        dv.line([(0, i), (w * scale, i)], fill=(0, 0, 0, a))
    img.alpha_composite(vig)
    return img


def make_focus_icon(w: int, h: int) -> Image.Image:
    """Icono de foco (4:3): tecla play + wordmark DalePlay."""
    S = 4  # supersampling
    W, H = w * S, h * S
    img = base_scene(w, h, S)
    # Borde fino interior para que la tarjeta se lea sobre fondos claros/oscuros
    d = ImageDraw.Draw(img)
    inset = int(min(W, H) * 0.045)
    d.rounded_rectangle(
        [inset, inset, W - inset, H - inset],
        radius=int(min(W, H) * 0.085),
        outline=(255, 255, 255, 26),
        width=max(2, int(S * 1.4)),
    )
    mark_px = int(H * 0.50)
    mark = draw_mark(S, mark_px // S)
    mark = mark.resize((mark_px, mark_px), Image.Resampling.LANCZOS)
    img.alpha_composite(mark, ((W - mark_px) // 2, int(H * 0.13)))
    draw = ImageDraw.Draw(img)
    # Wordmark
    fs = int(H * 0.185)
    font = ImageFont.truetype(FONT_BOLD, fs)
    wordmark(draw, font, W / 2, H * 0.66, S)

    return img.convert("RGB").resize((w, h), Image.Resampling.LANCZOS)


def make_side_icon(w: int, h: int) -> Image.Image:
    """Icono lateral (4:3): solo la tecla play, sin texto."""
    S = 4
    W, H = w * S, h * S
    img = base_scene(w, h, S)
    d = ImageDraw.Draw(img)
    inset = int(min(W, H) * 0.045)
    d.rounded_rectangle(
        [inset, inset, W - inset, H - inset],
        radius=int(min(W, H) * 0.085),
        outline=(255, 255, 255, 22),
        width=max(2, int(S * 1.2)),
    )
    mark_px = int(H * 0.62)
    mark = draw_mark(S, mark_px // S).resize((mark_px, mark_px), Image.Resampling.LANCZOS)
    img.alpha_composite(mark, ((W - mark_px) // 2, (H - mark_px) // 2))
    return img.convert("RGB").resize((w, h), Image.Resampling.LANCZOS)


def make_splash(w: int, h: int) -> Image.Image:
    S = 3
    W, H = w * S, h * S
    img = base_scene(w, h, S)
    mark_px = int(H * 0.32)
    mark = draw_mark(S, mark_px // S).resize((mark_px, mark_px), Image.Resampling.LANCZOS)
    img.alpha_composite(mark, ((W - mark_px) // 2, int(H * 0.20)))
    draw = ImageDraw.Draw(img)
    fs = int(H * 0.135)
    font = ImageFont.truetype(FONT_BOLD, fs)
    wordmark(draw, font, W / 2, H * 0.56, S)
    # Línea fina ámbar
    line_w = int(W * 0.085)
    ly = int(H * 0.735)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(
        [(W - line_w) // 2, ly, (W + line_w) // 2, ly + max(2, int(S * 2))],
        radius=2,
        fill=AMBER + (210,),
    )
    # Tagline con tracking amplio
    tag_font = ImageFont.truetype(FONT_BOLD, int(H * 0.032))
    draw_tracked_text(
        draw,
        "CINE Y SERIES EN CASA",
        tag_font,
        W / 2,
        H * 0.78,
        MUTED + (255,),
        tracking=int(H * 0.011),
    )
    return img.convert("RGB").resize((w, h), Image.Resampling.LANCZOS)


def make_button(w: int, h: int, focused: bool) -> Image.Image:
    """Fondo de botón (píldora) a tamaño exacto: idle oscuro o foco ámbar."""
    S = 4
    W, H = w * S, h * S
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    radius = int(H * 0.5)
    mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, W - 1, H - 1], radius=radius, fill=255)
    if focused:
        fill = gradient((W, H), (250, 205, 110), (239, 164, 34)).convert("RGBA")
        border = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(border).rounded_rectangle(
            [int(S), int(S), W - 1 - int(S), H - 1 - int(S)],
            radius=max(1, radius - int(S)),
            outline=(255, 231, 170, 255),
            width=max(1, int(S * 1.5)),
        )
        fill.alpha_composite(border)
    else:
        fill = Image.new("RGBA", (W, H), (18, 27, 43, 235))
        border = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(border).rounded_rectangle(
            [int(S), int(S), W - 1 - int(S), H - 1 - int(S)],
            radius=max(1, radius - int(S)),
            outline=(52, 73, 104, 255),
            width=max(1, int(S * 1.2)),
        )
        fill.alpha_composite(border)
    img.paste(fill, (0, 0), mask)
    return img.resize((w, h), Image.Resampling.LANCZOS)


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    btn_sizes = [(118, 42), (170, 46), (620, 48), (140, 42)]
    for bw, bh in btn_sizes:
        make_button(bw, bh, False).save(os.path.join(OUT_DIR, f"button_{bw}x{bh}_idle.png"), "PNG", optimize=True)
        make_button(bw, bh, True).save(os.path.join(OUT_DIR, f"button_{bw}x{bh}_focus.png"), "PNG", optimize=True)
        print(f"button_{bw}x{bh}: ok")
    targets = {
        "icon_focus_fhd.png": make_focus_icon(540, 405),
        "icon_focus_hd.png": make_focus_icon(290, 218),
        "icon_focus_sd.png": make_focus_icon(214, 144),
        "icon_side_hd.png": make_side_icon(124, 93),
        "icon_side_sd.png": make_side_icon(94, 71),
        "splash_screen_fhd.png": make_splash(1920, 1080),
        "splash_screen_hd.png": make_splash(1280, 720),
        "splash_screen_sd.png": make_splash(720, 480),
    }
    for name, image in targets.items():
        path = os.path.join(OUT_DIR, name)
        image.save(path, "PNG", optimize=True)
        print(f"{name}: {image.size[0]}x{image.size[1]} ({os.path.getsize(path)} bytes)")


if __name__ == "__main__":
    main()
