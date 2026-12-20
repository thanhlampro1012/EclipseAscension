"""Build 5 seamless 1024x1024 RGBA stylized anime VFX textures for Wave 12.

Generates into game/assets/vfx/:
  - vfx_flame_scroll.png      (seamless X/Y rising anime flame licks + soot wisps)
  - vfx_water_caustic.png     (seamless X/Y cellular Voronoi foam + current bands)
  - vfx_lightning_ribbon.png  (seamless X jagged multi-strand arcs, padded V edges)
  - vfx_slash_brush.png       (calligraphic tapered anime blade-slash brush stroke)
  - vfx_erosion_noise.png     (seamless X/Y Voronoi + fBm + stretched streak noise)

All original procedural textures (CC0 1.0 Universal / Project Original).
Deterministic seeds; prints byte sizes and SHA-256 hashes for custom_assets/LICENSES.md.
"""

from __future__ import annotations

import hashlib
import os
import numpy as np
from PIL import Image

OUT_DIR = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    "game",
    "assets",
    "vfx",
)
SIZE = 1024


def smoothstep(e0: float | np.ndarray, e1: float | np.ndarray, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - e0) / np.maximum(1e-6, e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def tileable_value_noise(size: int, freq_x: int, freq_y: int, seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    grid = rng.random((freq_y, freq_x), dtype=np.float32)

    y = np.arange(size, dtype=np.float32) * (freq_y / float(size))
    x = np.arange(size, dtype=np.float32) * (freq_x / float(size))
    y0 = np.floor(y).astype(np.int32) % freq_y
    x0 = np.floor(x).astype(np.int32) % freq_x
    y1 = (y0 + 1) % freq_y
    x1 = (x0 + 1) % freq_x
    fy = y - np.floor(y)
    fx = x - np.floor(x)
    sy = fy * fy * (3.0 - 2.0 * fy)
    sx = fx * fx * (3.0 - 2.0 * fx)

    v00 = grid[y0[:, None], x0[None, :]]
    v10 = grid[y0[:, None], x1[None, :]]
    v01 = grid[y1[:, None], x0[None, :]]
    v11 = grid[y1[:, None], x1[None, :]]

    top = v00 + (v10 - v00) * sx[None, :]
    bot = v01 + (v11 - v01) * sx[None, :]
    return top + (bot - top) * sy[:, None]


def tileable_fbm(
    size: int,
    base_fx: int,
    base_fy: int,
    octaves: int,
    seed: int,
    persistence: float = 0.52,
) -> np.ndarray:
    acc = np.zeros((size, size), dtype=np.float32)
    amp = 1.0
    total = 0.0
    for o in range(octaves):
        fx = base_fx * (2 ** o)
        fy = base_fy * (2 ** o)
        acc += tileable_value_noise(size, fx, fy, seed + o * 97) * amp
        total += amp
        amp *= persistence
    out = acc / max(1e-6, total)
    out = (out - out.min()) / max(1e-6, out.max() - out.min())
    return out


def tileable_voronoi(
    size: int, cells_x: int, cells_y: int, seed: int
) -> tuple[np.ndarray, np.ndarray]:
    """Return (F1, F2-F1) tileable Voronoi distance fields on [0, 1]."""
    rng = np.random.default_rng(seed)
    pts_x = (np.arange(cells_x)[None, :] + rng.random((cells_y, cells_x))) / float(cells_x)
    pts_y = (np.arange(cells_y)[:, None] + rng.random((cells_y, cells_x))) / float(cells_y)

    # Evaluate on a slightly coarser grid if cell count is high, then upsample smoothly for crisp fast gen
    eval_sz = size if (cells_x * cells_y <= 144) else 512
    yy = (np.arange(eval_sz, dtype=np.float32) + 0.5) / float(eval_sz)
    xx = (np.arange(eval_sz, dtype=np.float32) + 0.5) / float(eval_sz)
    cy = np.floor(yy * cells_y).astype(np.int32)
    cx = np.floor(xx * cells_x).astype(np.int32)

    f1 = np.full((eval_sz, eval_sz), 10.0, dtype=np.float32)
    f2 = np.full((eval_sz, eval_sz), 10.0, dtype=np.float32)

    for dy in (-1, 0, 1):
        ny = (cy + dy) % cells_y
        for dx in (-1, 0, 1):
            nx = (cx + dx) % cells_x
            px = pts_x[ny[:, None], nx[None, :]]
            py = pts_y[ny[:, None], nx[None, :]]
            rx = xx[None, :] - px
            ry = yy[:, None] - py
            # Wrap shortest toroidal distance
            rx -= np.round(rx)
            ry -= np.round(ry)
            d = np.sqrt((rx * cells_x) ** 2 + (ry * cells_y) ** 2)
            mask1 = d < f1
            f2 = np.where(mask1, f1, np.minimum(f2, d))
            f1 = np.where(mask1, d, f1)

    edge = np.clip(f2 - f1, 0.0, 1.0)
    f1 = np.clip(f1 / 1.15, 0.0, 1.0)
    if eval_sz != size:
        im1 = Image.fromarray((f1 * 255.0).astype(np.uint8), mode="L").resize(
            (size, size), Image.Resampling.BICUBIC
        )
        ime = Image.fromarray((edge * 255.0).astype(np.uint8), mode="L").resize(
            (size, size), Image.Resampling.BICUBIC
        )
        f1 = np.asarray(im1, dtype=np.float32) / 255.0
        edge = np.asarray(ime, dtype=np.float32) / 255.0
    return f1, edge


def save_rgba(filename: str, r: np.ndarray, g: np.ndarray, b: np.ndarray, a: np.ndarray) -> None:
    arr = np.stack(
        [
            np.clip(r * 255.0, 0, 255).astype(np.uint8),
            np.clip(g * 255.0, 0, 255).astype(np.uint8),
            np.clip(b * 255.0, 0, 255).astype(np.uint8),
            np.clip(a * 255.0, 0, 255).astype(np.uint8),
        ],
        axis=-1,
    )
    path = os.path.join(OUT_DIR, filename)
    Image.fromarray(arr, mode="RGBA").save(path, format="PNG", optimize=True)
    with open(path, "rb") as f:
        data = f.read()
    sha = hashlib.sha256(data).hexdigest()
    print(f"SAVED {filename} size={len(data)} sha256={sha} mean_a={a.mean():.3f}")


def build_flame_scroll() -> None:
    """Seamless X/Y stylized anime flame licks: R=sharp hot licks, G=secondary wisps, B=soot curls, A=sheet mask."""
    yy, xx = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32) / float(SIZE)
    warp_x = tileable_fbm(SIZE, 4, 3, 4, 101, 0.55) - 0.5
    warp_y = tileable_fbm(SIZE, 5, 4, 4, 211, 0.50) - 0.5

    # Vertical stretched flame streaks with sinuous horizontal sway (seamless X/Y)
    u_w = (xx + warp_x * 0.24 + 0.045 * np.sin((yy * 2.0 + warp_y * 0.45) * 2.0 * np.pi)) % 1.0
    v_w = (yy + warp_y * 0.14) % 1.0

    # Sample tileable noise on warped integer grid indices via periodic lookup
    def sample_wrap(field: np.ndarray, ux: np.ndarray, vy: np.ndarray) -> np.ndarray:
        iy = (vy * SIZE).astype(np.int32) % SIZE
        ix = (ux * SIZE).astype(np.int32) % SIZE
        return field[iy, ix]

    tall_licks = tileable_fbm(SIZE, 8, 3, 4, 307, 0.56)
    fine_wisps = tileable_fbm(SIZE, 16, 6, 4, 419, 0.50)
    soot_curls = tileable_fbm(SIZE, 6, 5, 3, 523, 0.55)

    n_main = sample_wrap(tall_licks, u_w, v_w)
    n_fine = sample_wrap(fine_wisps, (xx + warp_x * 0.30) % 1.0, (yy * 1.0 + warp_y * 0.22) % 1.0)
    n_soot = sample_wrap(soot_curls, (xx - warp_x * 0.18) % 1.0, (yy - warp_y * 0.15) % 1.0)

    # Periodic directional licking tongues (6 tall staggered tongues wrapping cleanly in X & Y)
    wave_a = 0.5 + 0.5 * np.cos((u_w * 6.0 + np.sin(v_w * 4.0 * np.pi) * 0.32) * 2.0 * np.pi)
    wave_b = 0.5 + 0.5 * np.cos((u_w * 10.0 - np.sin(v_w * 2.0 * np.pi) * 0.48 + 0.25) * 2.0 * np.pi)

    # Sharp cel-like stylized flame tongues (NOT round blobs, crisp negative space between tongues!)
    core_licks = smoothstep(0.46, 0.78, n_main * 0.62 + wave_a * 0.44 + n_fine * 0.20)
    hot_spires = smoothstep(0.56, 0.86, core_licks * 0.72 + wave_b * 0.28 + n_fine * 0.18)
    soot_band = smoothstep(0.32, 0.68, n_soot * 0.65 + n_main * 0.35) * (1.0 - hot_spires * 0.58)
    alpha_mask = np.clip(smoothstep(0.36, 0.64, n_main * 0.52 + n_fine * 0.22 + wave_a * 0.38), 0.0, 1.0)

    save_rgba("vfx_flame_scroll.png", hot_spires, core_licks, soot_band, alpha_mask)


def build_water_caustic() -> None:
    """Seamless X/Y hydro foam & Voronoi caustics: R=crisp foam crests, G=current bands, B=refraction cells, A=density."""
    yy, xx = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32) / float(SIZE)
    f1_a, edge_a = tileable_voronoi(SIZE, 9, 9, 601)
    f1_b, edge_b = tileable_voronoi(SIZE, 16, 16, 709)
    flow = tileable_fbm(SIZE, 5, 5, 4, 811, 0.52)

    # Crisp anime seafoam lattice along Voronoi ridge edges (f2-f1 close to 0 -> bright crest!)
    crest_a = 1.0 - smoothstep(0.02, 0.16, edge_a + (flow - 0.5) * 0.09)
    crest_b = 1.0 - smoothstep(0.015, 0.13, edge_b)
    foam = np.clip(crest_a * 0.92 + crest_b * 0.55, 0.0, 1.0)

    # Flowing diagonal spiral water current ribbons (seamless integer frequencies)
    swirl = 0.5 + 0.5 * np.sin((xx * 3.0 + yy * 2.0 + flow * 0.85) * 2.0 * np.pi)
    swirl2 = 0.5 + 0.5 * np.sin((xx * 5.0 - yy * 3.0 - flow * 0.65) * 2.0 * np.pi)
    currents = smoothstep(0.28, 0.82, swirl * 0.58 + swirl2 * 0.42 + flow * 0.25)

    caustic = np.clip(np.power(np.clip(f1_a * 0.65 + f1_b * 0.35, 0.0, 1.0), 1.35) * 1.15, 0.0, 1.0)
    alpha = np.clip(0.22 + currents * 0.52 + foam * 0.48, 0.0, 1.0)

    save_rgba("vfx_water_caustic.png", foam, currents, caustic, alpha)


def _draw_bolt_ribbon(
    canvas_core: np.ndarray,
    canvas_glow: np.ndarray,
    y_center: float,
    amp: float,
    width_core: float,
    width_glow: float,
    freq: int,
    seed: int,
    add_forks: bool = True,
) -> None:
    """Rasterize a horizontally seamless jagged lightning bolt across U with optional forked micro-branches."""
    rng = np.random.default_rng(seed)
    xs = np.arange(SIZE, dtype=np.float32) / float(SIZE)
    yy = np.arange(SIZE, dtype=np.float32) / float(SIZE)

    # Periodic piecewise linear jagged path along X (wraps cleanly at U=0 and U=1)
    n_knots = max(12, freq)
    offsets = rng.uniform(-amp, amp, size=n_knots).astype(np.float32)
    # Add high-frequency jitter knots
    knots_u = np.linspace(0.0, 1.0, n_knots, endpoint=False)
    pos = xs * n_knots
    i0 = np.floor(pos).astype(np.int32) % n_knots
    i1 = (i0 + 1) % n_knots
    f = pos - np.floor(pos)
    path = offsets[i0] * (1.0 - f) + offsets[i1] * f

    # Sharp micro-jags
    micro_n = n_knots * 3
    m_off = rng.uniform(-amp * 0.36, amp * 0.36, size=micro_n).astype(np.float32)
    mp = xs * micro_n
    mi0 = np.floor(mp).astype(np.int32) % micro_n
    mi1 = (mi0 + 1) % micro_n
    mf = mp - np.floor(mp)
    path = y_center + path + (m_off[mi0] * (1.0 - mf) + m_off[mi1] * mf)

    dist = np.abs(yy[:, None] - path[None, :])
    core = np.exp(-np.square(dist / max(1e-4, width_core)))
    glow = np.exp(-np.square(dist / max(1e-4, width_glow)))
    canvas_core[:] = np.maximum(canvas_core, core)
    canvas_glow[:] = np.maximum(canvas_glow, glow)

    if add_forks:
        n_forks = 14
        for fk in range(n_forks):
            u0 = int(rng.integers(0, SIZE))
            y0 = float(path[u0])
            sign_y = -1.0 if (fk % 2 == 0) else 1.0
            length_px = int(rng.integers(75, 195))
            slope_y = sign_y * float(rng.uniform(0.00055, 0.00145))
            cur_y = y0
            for s in range(length_px):
                ux = (u0 + s) % SIZE
                cur_y += slope_y + float(rng.uniform(-0.0028, 0.0028))
                cur_y = float(np.clip(cur_y, 0.11, 0.89))
                taper = 1.0 - float(s) / float(length_px)
                wc = max(0.0016, width_core * 0.62 * taper)
                wg = max(0.005, width_glow * 0.65 * taper)
                # Local band update for speed
                y_lo = max(0, int((cur_y - wg * 3.0) * SIZE))
                y_hi = min(SIZE, int((cur_y + wg * 3.0) * SIZE) + 1)
                if y_hi <= y_lo:
                    continue
                dy = np.abs(yy[y_lo:y_hi] - cur_y)
                c_col = np.exp(-np.square(dy / wc)) * (0.45 + 0.55 * taper)
                g_col = np.exp(-np.square(dy / wg)) * (0.40 + 0.60 * taper)
                canvas_core[y_lo:y_hi, ux] = np.maximum(canvas_core[y_lo:y_hi, ux], c_col)
                canvas_glow[y_lo:y_hi, ux] = np.maximum(canvas_glow[y_lo:y_hi, ux], g_col)


def build_lightning_ribbon() -> None:
    """Seamless X jagged multi-strand lightning arcs padded to 0 alpha at V<0.08 & V>0.92."""
    core = np.zeros((SIZE, SIZE), dtype=np.float32)
    glow = np.zeros((SIZE, SIZE), dtype=np.float32)
    _draw_bolt_ribbon(core, glow, 0.50, 0.10, 0.0062, 0.022, 22, 901, True)
    _draw_bolt_ribbon(core, glow, 0.30, 0.085, 0.0044, 0.017, 26, 947, True)
    _draw_bolt_ribbon(core, glow, 0.70, 0.085, 0.0044, 0.017, 28, 991, True)

    flicker = tileable_fbm(SIZE, 12, 4, 3, 1013, 0.55)
    yy = np.linspace(0.0, 1.0, SIZE, dtype=np.float32)[:, None]
    # Hard-clip safety margin so ribbons never show square texture borders
    v_pad = smoothstep(0.08, 0.18, yy) * (1.0 - smoothstep(0.82, 0.92, yy))

    r = np.clip(core * 1.25 * v_pad, 0.0, 1.0)
    g = np.clip(np.maximum(core, glow * 0.92) * v_pad, 0.0, 1.0)
    b = np.clip(flicker * v_pad, 0.0, 1.0)
    a = np.clip(np.maximum(core, glow * 0.85) * v_pad, 0.0, 1.0)
    save_rgba("vfx_lightning_ribbon.png", r, g, b, a)


def build_slash_brush() -> None:
    """Calligraphic anime blade-slash brush stroke: U=0 tail -> U=1 lead tip, V=0 inner ink -> V=1 razor edge."""
    yy, xx = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32) / float(SIZE)
    streak = tileable_fbm(SIZE, 4, 24, 4, 1103, 0.56)
    fine = tileable_fbm(SIZE, 8, 42, 3, 1201, 0.52)

    # Tapered arc silhouette: widest near U=0.68, sharp tapered calligraphic point at U=0.98 and trailing U=0.04
    head_taper = 1.0 - smoothstep(0.82, 0.995, xx)
    tail_taper = smoothstep(0.02, 0.42, xx + (streak - 0.5) * 0.18)
    env_u = tail_taper * head_taper

    # Cross-section thickness along V (1.0 = outer razor leading edge, 0.0 = inner ink wake)
    lead_pos = 0.90 - 0.04 * (1.0 - xx)
    razor_dist = np.abs(yy - lead_pos)
    razor = np.exp(-np.square(razor_dist / (0.018 + 0.014 * env_u))) * smoothstep(0.06, 0.40, xx) * (1.0 - smoothstep(0.92, 1.0, xx))

    # Swept dry-brush plasma body streaks
    body_width = 0.16 + 0.54 * env_u
    inner_edge = lead_pos - body_width
    dry_cut = smoothstep(0.28, 0.62, streak * 0.72 + fine * 0.28 + (yy - inner_edge) * 0.85)
    body_mask = smoothstep(inner_edge - 0.05, inner_edge + 0.12, yy) * (1.0 - smoothstep(lead_pos + 0.015, lead_pos + 0.055, yy))
    body = body_mask * dry_cut * env_u

    # Secondary crisp inner wake line
    wake = np.exp(-np.square((yy - (lead_pos - 0.22 * env_u - 0.05)) / 0.014)) * smoothstep(0.14, 0.52, xx) * (1.0 - smoothstep(0.86, 0.99, xx))

    # Subtle trailing spark flecks near the outer crescent
    rng = np.random.default_rng(1307)
    flecks = np.zeros((SIZE, SIZE), dtype=np.float32)
    for _ in range(95):
        fu = int(rng.integers(int(SIZE * 0.08), int(SIZE * 0.88)))
        fv = int(rng.integers(int(SIZE * 0.28), int(SIZE * 0.92)))
        rx = int(rng.integers(8, 28))
        ry = int(rng.integers(2, 5))
        y0, y1 = max(0, fv - ry * 2), min(SIZE, fv + ry * 2)
        x0, x1 = max(0, fu - rx * 2), min(SIZE, fu + rx * 2)
        gy, gx = np.mgrid[y0:y1, x0:x1]
        d = ((gx - fu) / float(rx)) ** 2 + ((gy - fv) / float(ry)) ** 2
        flecks[y0:y1, x0:x1] = np.maximum(flecks[y0:y1, x0:x1], np.exp(-d * 1.8) * float(rng.uniform(0.55, 1.0)))

    # Outer edge soft fade on V borders
    v_guard = smoothstep(0.02, 0.08, yy) * (1.0 - smoothstep(0.95, 0.995, yy))

    r = np.clip((razor * 1.15 + wake * 0.72 + flecks * 0.95) * v_guard, 0.0, 1.0)
    g = np.clip((body * 0.95 + razor * 0.85 + wake * 0.55) * v_guard, 0.0, 1.0)
    b = np.clip((body_mask * (1.0 - smoothstep(0.45, 0.85, yy)) * (0.45 + 0.55 * streak) * env_u) * v_guard, 0.0, 1.0)
    a = np.clip(np.maximum(np.maximum(body * 0.96, razor), np.maximum(wake * 0.88, flecks * 0.90)) * v_guard, 0.0, 1.0)
    save_rgba("vfx_slash_brush.png", r, g, b, a)


def build_erosion_noise() -> None:
    """Seamless X/Y erosion pack: R=Voronoi cellular crack/tear, G=smooth 4-octave fBm, B=stretched streaks, A=radial helper."""
    yy, xx = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32) / float(SIZE)
    f1, edge = tileable_voronoi(SIZE, 10, 10, 1409)
    vor_pack = np.clip((1.0 - edge) * 0.55 + f1 * 0.45, 0.0, 1.0)
    fbm_smooth = tileable_fbm(SIZE, 5, 5, 4, 1511, 0.52)
    streaks = tileable_fbm(SIZE, 16, 4, 4, 1607, 0.54)
    rad = np.sqrt((xx - 0.5) ** 2 + (yy - 0.5) ** 2) * 2.0
    vignette = 1.0 - smoothstep(0.15, 0.98, rad)
    save_rgba("vfx_erosion_noise.png", vor_pack, fbm_smooth, streaks, vignette)


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    build_flame_scroll()
    build_water_caustic()
    build_lightning_ribbon()
    build_slash_brush()
    build_erosion_noise()


if __name__ == "__main__":
    main()
