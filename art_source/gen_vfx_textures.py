#!/usr/bin/env python3
"""Generate 4 crisp 512x512 RGBA VFX textures for ECLIPSE: Ascension (100% pure Python stdlib):
  - game/assets/vfx/fx_fire_flipbook.png      (4x4 animated fire + billowing smoke explosion)
  - game/assets/vfx/fx_lightning_flipbook.png (4x4 animated forked anime lightning bolts)
  - game/assets/vfx/fx_slash_arc.png          (calligraphic anime razor crescent slash)
  - game/assets/vfx/fx_smoke_ring.png         (turbulent radial shockwave dust ring)
"""
from __future__ import annotations
import math
import struct
import zlib
from pathlib import Path

OUT_DIR = Path(__file__).resolve().parent.parent / "game" / "assets" / "vfx"
OUT_DIR.mkdir(parents=True, exist_ok=True)


def write_png(path: Path, width: int, height: int, rgba: bytearray) -> None:
    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    stride = width * 4
    raw = bytearray((stride + 1) * height)
    for y in range(height):
        raw[y * (stride + 1)] = 0
        raw[y * (stride + 1) + 1 : (y + 1) * (stride + 1)] = rgba[y * stride : (y + 1) * stride]

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(bytes(raw), 6)) + chunk(b"IEND", b"")
    path.write_bytes(png)


def h2(ix: int, iy: int, seed: int) -> float:
    n = (ix * 374761393 + iy * 668265263 + seed * 1442695041) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0


def vnoise(x: float, y: float, seed: int) -> float:
    ix = math.floor(x)
    iy = math.floor(y)
    fx = x - ix
    fy = y - iy
    ux = fx * fx * (3.0 - 2.0 * fx)
    uy = fy * fy * (3.0 - 2.0 * fy)
    a = h2(ix, iy, seed)
    b = h2(ix + 1, iy, seed)
    c = h2(ix, iy + 1, seed)
    d = h2(ix + 1, iy + 1, seed)
    return (a * (1.0 - ux) + b * ux) * (1.0 - uy) + (c * (1.0 - ux) + d * ux) * uy


def fbm(x: float, y: float, seed: int) -> float:
    return (
        0.54 * vnoise(x, y, seed)
        + 0.28 * vnoise(x * 2.07 + 3.1, y * 2.07 - 1.7, seed + 19)
        + 0.18 * vnoise(x * 4.21 - 5.3, y * 4.21 + 2.9, seed + 47)
    )


def clamp01(v: float) -> float:
    return 0.0 if v < 0.0 else (1.0 if v > 1.0 else v)


def smoothstep(e0: float, e1: float, x: float) -> float:
    t = clamp01((x - e0) / max(1e-6, e1 - e0))
    return t * t * (3.0 - 2.0 * t)


def gen_fire_flipbook(size: int = 512) -> None:
    cell = size // 4
    buf = bytearray(size * size * 4)
    for fy in range(4):
        for fx in range(4):
            f_idx = fy * 4 + fx
            t = f_idx / 15.0
            # Expanding fireball -> rising flame -> dissipating dark smoke cloud
            rad = 0.28 + 0.60 * math.sqrt(t)
            heat = 1.0 - smoothstep(0.18, 0.92, t)
            smoke_grow = smoothstep(0.10, 0.55, t) * (1.0 - smoothstep(0.74, 1.0, t))
            for ly in range(cell):
                v = (ly / (cell - 1)) * 2.0 - 1.0
                for lx in range(cell):
                    u = (lx / (cell - 1)) * 2.0 - 1.0
                    # Slight upward buoyancy
                    uy = v + t * 0.22
                    r = math.hypot(u, uy)
                    ang = math.atan2(uy, u)
                    n = fbm(u * 3.4 + math.cos(ang) * 0.5, uy * 3.4 - t * 3.2, 11 + f_idx * 3)
                    billow = fbm(u * 6.5 - t * 1.4, uy * 6.5 - t * 5.0, 91 + f_idx)
                    dist = r - rad + (n - 0.5) * 0.42
                    alpha_shape = (1.0 - smoothstep(-0.16, 0.14, dist)) * (1.0 - smoothstep(0.75, 1.0, max(abs(u), abs(v))))
                    alpha = clamp01(alpha_shape * (0.45 + 0.55 * (1.0 - t * 0.65)) * (0.65 + 0.55 * billow))
                    # R = white-hot core, G = vivid flame tongue, B = charcoal smoke puff
                    core = clamp01((1.0 - smoothstep(0.0, rad * 0.52, r + (n - 0.5) * 0.22)) * heat * 1.45)
                    flame = clamp01((1.0 - smoothstep(0.0, rad * 0.88, r + (billow - 0.5) * 0.34)) * (0.35 + 0.85 * heat))
                    smoke = clamp01(alpha_shape * (0.42 + 0.58 * n) * (0.35 + 0.65 * smoke_grow))
                    px = ((fy * cell + ly) * size + (fx * cell + lx)) * 4
                    buf[px] = int(core * 255)
                    buf[px + 1] = int(flame * 255)
                    buf[px + 2] = int(smoke * 255)
                    buf[px + 3] = int(alpha * 255)
    write_png(OUT_DIR / "fx_fire_flipbook.png", size, size, buf)
    print("WROTE fx_fire_flipbook.png")


def dist_seg(px: float, py: float, ax: float, ay: float, bx: float, by: float) -> float:
    vx, vy = bx - ax, by - ay
    wx, wy = px - ax, py - ay
    l2 = vx * vx + vy * vy
    t = clamp01((wx * vx + wy * vy) / max(1e-8, l2))
    dx, dy = px - (ax + vx * t), py - (ay + vy * t)
    return math.hypot(dx, dy)


def gen_lightning_flipbook(size: int = 512) -> None:
    cell = size // 4
    buf = bytearray(size * size * 4)
    for fy in range(4):
        for fx in range(4):
            f_idx = fy * 4 + fx
            # Build jagged main trunk + 4 sharp forked branches per frame
            segs = []
            pts = []
            steps = 11
            x_cur = 0.0
            for s in range(steps + 1):
                ty = -0.94 + 1.88 * (s / steps)
                if 0 < s < steps:
                    x_cur += (h2(s, f_idx, 307) - 0.5) * 0.44
                    x_cur = max(-0.55, min(0.55, x_cur))
                else:
                    x_cur = (h2(s, f_idx, 509) - 0.5) * 0.16
                pts.append((x_cur, ty))
            for s in range(steps):
                segs.append((pts[s][0], pts[s][1], pts[s + 1][0], pts[s + 1][1], 1.0))
                if s in (2, 4, 6, 8):
                    sgn = 1.0 if (s + f_idx) % 2 == 0 else -1.0
                    bx0, by0 = pts[s]
                    bx1 = bx0 + sgn * (0.20 + 0.24 * h2(s, f_idx, 701))
                    by1 = by0 + 0.18 + 0.14 * h2(s, f_idx, 811)
                    bx2 = bx1 + sgn * (0.14 + 0.18 * h2(s, f_idx, 919))
                    by2 = by1 + 0.16
                    segs.append((bx0, by0, bx1, by1, 0.62))
                    segs.append((bx1, by1, bx2, by2, 0.42))

            for ly in range(cell):
                v = (ly / (cell - 1)) * 2.0 - 1.0
                for lx in range(cell):
                    u = (lx / (cell - 1)) * 2.0 - 1.0
                    core_v = 0.0
                    glow_v = 0.0
                    for ax, ay, bx, by, w in segs:
                        d = dist_seg(u, v, ax, ay, bx, by)
                        c = math.exp(-((d / (0.024 * w)) ** 2)) * w
                        g = math.exp(-((d / (0.11 * w)) ** 1.5)) * w
                        if c > core_v:
                            core_v = c
                        if g > glow_v:
                            glow_v = g
                    edge = 1.0 - smoothstep(0.84, 1.0, max(abs(u), abs(v)))
                    core_v = clamp01(core_v * edge)
                    glow_v = clamp01(glow_v * edge)
                    alpha = clamp01(max(core_v, glow_v * 0.85))
                    px = ((fy * cell + ly) * size + (fx * cell + lx)) * 4
                    buf[px] = int(core_v * 255)
                    buf[px + 1] = int(glow_v * 255)
                    buf[px + 2] = int(clamp01(glow_v * 0.65) * 255)
                    buf[px + 3] = int(alpha * 255)
    write_png(OUT_DIR / "fx_lightning_flipbook.png", size, size, buf)
    print("WROTE fx_lightning_flipbook.png")


def gen_slash_arc(size: int = 512) -> None:
    buf = bytearray(size * size * 4)
    for y in range(size):
        v = (y / (size - 1)) * 2.0 - 1.0
        for x in range(size):
            u = (x / (size - 1)) * 2.0 - 1.0
            r = math.hypot(u, v)
            ang = math.atan2(v, u)  # -pi .. pi
            # Tapered 230-degree razor crescent sweeping around the blade arc
            arc_t = clamp01((ang + 2.2) / 4.2)
            taper = math.sin(arc_t * math.pi) ** 0.72
            n1 = fbm(ang * 5.2, r * 9.0, 211)
            n2 = vnoise(ang * 18.0, r * 24.0, 419)
            outer_r = 0.88 - 0.04 * (1.0 - taper)
            width = (0.28 * taper + 0.05) * (0.76 + 0.44 * n1)
            in_ring = smoothstep(outer_r - width, outer_r - width * 0.25, r) * (1.0 - smoothstep(outer_r - 0.03, outer_r + 0.02, r))
            razor = math.exp(-(((r - (outer_r - 0.028)) / 0.026) ** 2)) * taper
            wake = in_ring * (0.45 + 0.55 * n1) * (1.0 - smoothstep(0.35, 0.95, (outer_r - r) / max(0.05, width)))
            sparks = smoothstep(0.76, 0.94, n2) * in_ring * taper
            ink = clamp01(wake * (1.0 - razor * 0.85))
            alpha = clamp01(max(razor, wake * 0.92, sparks) * smoothstep(0.0, 0.08, taper))
            px = (y * size + x) * 4
            buf[px] = int(clamp01(razor + sparks * 0.9) * 255)
            buf[px + 1] = int(clamp01(wake) * 255)
            buf[px + 2] = int(clamp01(ink) * 255)
            buf[px + 3] = int(alpha * 255)
    write_png(OUT_DIR / "fx_slash_arc.png", size, size, buf)
    print("WROTE fx_slash_arc.png")


def gen_smoke_ring(size: int = 512) -> None:
    buf = bytearray(size * size * 4)
    for y in range(size):
        v = (y / (size - 1)) * 2.0 - 1.0
        for x in range(size):
            u = (x / (size - 1)) * 2.0 - 1.0
            r = math.hypot(u, v)
            ang = math.atan2(v, u)
            n = fbm(math.cos(ang) * 3.5 + u * 2.5, math.sin(ang) * 3.5 + v * 2.5, 613)
            ring = math.exp(-(((r - 0.62 + (n - 0.5) * 0.22) / 0.18) ** 2))
            streaks = (0.5 + 0.5 * math.sin(ang * 16.0 + n * 4.0)) * ring
            edge = 1.0 - smoothstep(0.84, 1.0, r)
            a = clamp01((ring * 0.72 + streaks * 0.42) * edge * (0.55 + 0.65 * n))
            px = (y * size + x) * 4
            buf[px] = int(clamp01(streaks) * 255)
            buf[px + 1] = int(clamp01(ring) * 255)
            buf[px + 2] = int(clamp01(n * ring) * 255)
            buf[px + 3] = int(a * 255)
    write_png(OUT_DIR / "fx_smoke_ring.png", size, size, buf)
    print("WROTE fx_smoke_ring.png")


if __name__ == "__main__":
    gen_fire_flipbook(512)
    gen_lightning_flipbook(512)
    gen_slash_arc(512)
    gen_smoke_ring(512)
