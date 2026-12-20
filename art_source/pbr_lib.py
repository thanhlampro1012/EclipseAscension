"""
Wave-7 Procedural PBR Texture Synthesizer (100% Original, CC0 / Project Asset)
Generates crisp, seamless Albedo, Normal, Roughness, and Emissive texture packs
into _temp/pbr_tex/ for Blender GLB embedding (both Bosses and 7/7 High-Craft Maps).
"""
import math
import os
import numpy as np
from PIL import Image

OUT_DIR = r"d:\GITHUB\EclipseAscension\_temp\pbr_tex"


def _tile_noise(size, freq, seed=0):
    rng = np.random.default_rng(seed)
    grid = rng.random((freq, freq), dtype=np.float32)
    y = np.linspace(0, freq, size, endpoint=False, dtype=np.float32)
    x = np.linspace(0, freq, size, endpoint=False, dtype=np.float32)
    yi = np.floor(y).astype(np.int32)
    xi = np.floor(x).astype(np.int32)
    yf = y - yi
    xf = x - xi
    u = xf * xf * (3.0 - 2.0 * xf)
    v = yf * yf * (3.0 - 2.0 * yf)
    x0 = xi % freq
    x1 = (xi + 1) % freq
    y0 = yi % freq
    y1 = (yi + 1) % freq
    c00 = grid[np.ix_(y0, x0)]
    c10 = grid[np.ix_(y0, x1)]
    c01 = grid[np.ix_(y1, x0)]
    c11 = grid[np.ix_(y1, x1)]
    top = c00 * (1.0 - u)[None, :] + c10 * u[None, :]
    bot = c01 * (1.0 - u)[None, :] + c11 * u[None, :]
    return top * (1.0 - v)[:, None] + bot * v[:, None]


def fbm(size, freqs=(4, 8, 16, 32, 64), weights=(0.45, 0.25, 0.15, 0.10, 0.05), seed=1):
    acc = np.zeros((size, size), dtype=np.float32)
    wsum = 0.0
    for i, (f, w) in enumerate(zip(freqs, weights)):
        acc += _tile_noise(size, f, seed + i * 37) * w
        wsum += w
    return acc / max(wsum, 1e-6)


def voronoi_cracks(size, cells=12, seed=7):
    rng = np.random.default_rng(seed)
    pts_x = (np.arange(cells)[None, :] + rng.uniform(0.12, 0.88, (cells, cells))) / cells
    pts_y = (np.arange(cells)[:, None] + rng.uniform(0.12, 0.88, (cells, cells))) / cells
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32) / size
    d1 = np.full((size, size), 1e9, dtype=np.float32)
    d2 = np.full((size, size), 1e9, dtype=np.float32)
    id_map = np.zeros((size, size), dtype=np.float32)
    cy = np.floor(yy * cells).astype(np.int32)
    cx = np.floor(xx * cells).astype(np.int32)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            ny = (cy + dy) % cells
            nx = (cx + dx) % cells
            px = pts_x[ny, nx]
            py = pts_y[ny, nx]
            ddx = xx - px
            ddx -= np.round(ddx)
            ddy = yy - py
            ddy -= np.round(ddy)
            dist = np.sqrt(ddx * ddx + ddy * ddy)
            mask1 = dist < d1
            d2 = np.where(mask1, d1, np.minimum(d2, dist))
            d1 = np.where(mask1, dist, d1)
            cid = ((ny * 37 + nx * 17) % 29) / 29.0
            id_map = np.where(mask1, cid, id_map)
    edge = np.clip((d2 - d1) * cells * 1.4, 0.0, 1.0)
    return edge, id_map


def height_to_normal(h, strength=3.6):
    gx = (np.roll(h, -1, axis=1) - np.roll(h, 1, axis=1)) * strength
    gy = (np.roll(h, -1, axis=0) - np.roll(h, 1, axis=0)) * strength
    nz = np.ones_like(h)
    nx = -gx
    ny = -gy
    inv_l = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz + 1e-8)
    r = np.clip((nx * inv_l * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
    g = np.clip((ny * inv_l * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
    b = np.clip((nz * inv_l * 0.5 + 0.5) * 255.0, 0, 255).astype(np.uint8)
    return np.stack([r, g, b], axis=-1)


def save_pack(name, albedo_rgb, height_f, roughness_f, normal_strength=3.6, emissive_rgb=None):
    os.makedirs(OUT_DIR, exist_ok=True)
    alb_u8 = np.clip(albedo_rgb * 255.0, 0, 255).astype(np.uint8)
    Image.fromarray(alb_u8, "RGB").save(os.path.join(OUT_DIR, f"{name}_albedo.png"))
    nrm_u8 = height_to_normal(height_f, normal_strength)
    Image.fromarray(nrm_u8, "RGB").save(os.path.join(OUT_DIR, f"{name}_normal.png"))
    rgh_u8 = np.clip(roughness_f * 255.0, 0, 255).astype(np.uint8)
    Image.fromarray(rgh_u8, "L").save(os.path.join(OUT_DIR, f"{name}_rough.png"))
    if emissive_rgb is not None:
        em_u8 = np.clip(emissive_rgb * 255.0, 0, 255).astype(np.uint8)
        Image.fromarray(em_u8, "RGB").save(os.path.join(OUT_DIR, f"{name}_emit.png"))


def _mix(a, b, t):
    t = np.clip(t, 0.0, 1.0)
    if a.ndim == 3 and t.ndim == 2:
        t = t[:, :, None]
    return a * (1.0 - t) + b * t


def _c(hex_or_rgb):
    return np.array(hex_or_rgb, dtype=np.float32)[None, None, :]


def _grid_uv(size):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32) / size
    return xx, yy


# ==============================================================================
# BOSS PBR PACKS (512x512 crisp detail — engraved steel, scales, lacquer, silk!)
# ==============================================================================
def gen_boss_textures(sz=512):
    xx, yy = _grid_uv(sz)
    n_fine = fbm(sz, (8, 16, 32, 64), (0.35, 0.30, 0.20, 0.15), seed=101)
    n_med = fbm(sz, (4, 8, 16, 32), (0.45, 0.25, 0.20, 0.10), seed=202)
    crk, cell_id = voronoi_cracks(sz, 10, seed=303)

    # 1. Dark Paladin Brushed Forged Steel & Subtle Filigree (Knight — zero glowing dot speckle!)
    panel_x = np.abs(np.sin(xx * math.tau * 3.0))
    panel_y = np.abs(np.sin(yy * math.tau * 3.0))
    seam = np.minimum(panel_x, panel_y)
    bevel = np.clip(seam * 11.0, 0.0, 1.0)
    brushed = np.sin(yy * math.tau * 42.0 + n_fine * 3.5) * 0.5 + 0.5
    scratch = np.clip((n_fine - 0.66) * 3.2, 0.0, 1.0)
    trim_band = (np.abs(seam - 0.14) < 0.032).astype(np.float32)
    h = bevel * 0.68 + brushed * 0.10 + trim_band * 0.22 + n_fine * 0.08 - scratch * 0.08
    alb = _mix(_c((0.06, 0.07, 0.10)), _c((0.18, 0.20, 0.26)), brushed * 0.45 + bevel * 0.45 + scratch * 0.25)
    alb = _mix(alb, _c((0.68, 0.52, 0.22)), trim_band * 0.72)
    alb = _mix(_c((0.02, 0.02, 0.04)), alb, bevel)
    rgh = np.clip(0.38 - trim_band * 0.12 + (1.0 - bevel) * 0.30 + n_fine * 0.14, 0.22, 0.86)
    emit = np.zeros_like(alb)
    save_pack("boss_knight", alb, h, rgh, 4.4, emit)

    # 2. Crimson O-Yoroi Laced Samurai Armor (Shogun)
    lam_y = (yy * 14.0) % 1.0
    lam_x = (xx * 24.0 + (np.floor(yy * 14.0) % 2) * 0.5) % 1.0
    plate_h = np.clip(1.0 - np.abs(lam_y - 0.55) * 2.2, 0.0, 1.0) * (1.0 - (lam_x < 0.08).astype(np.float32) * 0.6)
    cord = ((lam_y > 0.12) & (lam_y < 0.30) & (np.abs(lam_x - 0.5) < 0.16)).astype(np.float32)
    gold_rivet = (np.hypot((lam_x - 0.5) * 1.4, (lam_y - 0.68) * 1.6) < 0.14).astype(np.float32)
    h = plate_h * 0.65 + cord * 0.28 + gold_rivet * 0.35 + n_fine * 0.06
    alb = _mix(_c((0.09, 0.03, 0.05)), _c((0.46, 0.06, 0.10)), plate_h * 0.85 + n_fine * 0.15)
    alb = _mix(alb, _c((0.88, 0.22, 0.28)), cord * 0.9)
    alb = _mix(alb, _c((0.96, 0.78, 0.30)), gold_rivet)
    rgh = np.clip(0.24 + cord * 0.50 + (1.0 - plate_h) * 0.25, 0.14, 0.85)
    save_pack("boss_shogun", alb, h, rgh, 4.5)

    # 3. Gilded Celestial Mecha Ceramic & Hex Tech (Construct)
    hx = (xx * 10.0) % 1.0
    hy = (yy * 10.0 + (np.floor(xx * 10.0) % 2) * 0.5) % 1.0
    hex_edge = np.minimum(np.minimum(hx, 1.0 - hx), np.minimum(hy, 1.0 - hy))
    hex_groove = np.clip(hex_edge * 11.0, 0.0, 1.0)
    circuit = ((np.abs(hex_edge - 0.08) < 0.025) & (n_med > 0.44)).astype(np.float32)
    gold_band = (np.abs(yy * 4.0 - np.round(yy * 4.0)) < 0.06).astype(np.float32)
    h = hex_groove * 0.55 + gold_band * 0.30 + n_fine * 0.08
    alb = _mix(_c((0.12, 0.15, 0.22)), _c((0.88, 0.86, 0.80)), hex_groove)
    alb = _mix(alb, _c((0.94, 0.74, 0.26)), gold_band * 0.92)
    rgh = np.clip(0.22 - gold_band * 0.06 + (1.0 - hex_groove) * 0.30, 0.12, 0.70)
    emit = _c((0.16, 0.96, 0.88)) * circuit[:, :, None] * 1.0
    save_pack("boss_construct", alb, h, rgh, 4.0, emit)

    # 4. Seraphic Alabaster Cathedral Gold Relief (Archon)
    arch = np.sin(xx * math.tau * 6.0) * np.sin(yy * math.tau * 6.0)
    relief = np.clip(arch * 0.5 + 0.5, 0.0, 1.0)
    ring_pat = np.abs(np.sin(np.hypot(xx - 0.5, yy - 0.5) * math.tau * 5.0))
    gold_inlay = ((ring_pat < 0.18) | (relief > 0.82)).astype(np.float32)
    marble_v = np.clip(1.0 - np.abs(n_med - 0.5) * 14.0, 0.0, 1.0)
    h = 0.50 + gold_inlay * 0.35 + relief * 0.12 + n_fine * 0.05
    alb = _mix(_c((0.84, 0.86, 0.94)), _c((0.97, 0.97, 1.0)), n_fine)
    alb = _mix(alb, _c((0.62, 0.68, 0.84)), marble_v * 0.35)
    alb = _mix(alb, _c((0.98, 0.80, 0.30)), gold_inlay * 0.92)
    rgh = np.clip(0.24 - gold_inlay * 0.10 + n_fine * 0.08, 0.10, 0.55)
    emit = _c((1.0, 0.88, 0.44)) * (gold_inlay * (ring_pat < 0.09))[:, :, None]
    save_pack("boss_archon", alb, h, rgh, 3.8, emit)

    # 5. Shattered-Planet Rift Basalt (Behemoth — dark sculpted slate, zero cyan wireframe grid!)
    crk_b, id_b = voronoi_cracks(sz, 9, seed=505)
    rift = np.clip(1.0 - crk_b * 7.5, 0.0, 1.0) * (n_med > 0.62)
    slab_h = np.clip(crk_b * 2.2, 0.0, 1.0) * (0.65 + 0.35 * id_b) + n_fine * 0.25
    alb = _mix(_c((0.06, 0.08, 0.14)), _c((0.20, 0.26, 0.36)), n_med * 0.6 + id_b * 0.4)
    alb = _mix(alb, _c((0.18, 0.72, 0.88)), rift * 0.45)
    rgh = np.clip(0.68 - rift * 0.28 + n_fine * 0.18, 0.24, 0.92)
    emit = _c((0.14, 0.86, 0.98)) * (rift ** 1.6)[:, :, None] * 0.42
    save_pack("boss_behemoth", alb, slab_h, rgh, 5.2, emit)

    # 6. Storm Antler Iron & Frost-Bark Plate (Kirin — Ref #6)
    bark = np.sin(xx * math.tau * 14.0 + n_med * 9.0) * 0.5 + 0.5
    frost_crack = np.clip(1.0 - crk * 5.8, 0.0, 1.0)
    h = bark * 0.48 + crk * 0.30 + n_fine * 0.22
    alb = _mix(_c((0.12, 0.14, 0.20)), _c((0.36, 0.42, 0.52)), bark * 0.65 + n_fine * 0.35)
    alb = _mix(alb, _c((0.76, 0.88, 0.98)), np.clip((n_med - 0.58) * 3.5, 0.0, 1.0) * 0.7)
    alb = _mix(alb, _c((0.35, 0.90, 1.0)), frost_crack * 0.75)
    rgh = np.clip(0.55 - frost_crack * 0.35 + n_fine * 0.15, 0.18, 0.86)
    emit = _c((0.40, 0.90, 1.0)) * (frost_crack ** 1.5)[:, :, None]
    save_pack("boss_kirin", alb, h, rgh, 4.8, emit)

    # 7. Colossal Ancient Solar Bronze Monolith (Titan — weathered stone-bronze, zero noisy dots!)
    crk_t, id_t = voronoi_cracks(sz, 8, seed=707)
    bevel_t = np.clip(crk_t * 3.0, 0.0, 1.0)
    h = bevel_t * 0.68 + n_fine * 0.18 + n_med * 0.14
    alb = _mix(_c((0.10, 0.08, 0.09)), _c((0.36, 0.26, 0.14)), n_med * 0.55 + id_t * 0.45)
    alb = _mix(alb, _c((0.68, 0.50, 0.20)), np.clip((n_fine - 0.55) * 2.5, 0.0, 1.0) * 0.45)
    rgh = np.clip(0.48 + n_fine * 0.18 + (1.0 - bevel_t) * 0.22, 0.24, 0.88)
    emit = _c((1.0, 0.52, 0.10)) * (np.clip(1.0 - crk_t * 8.5, 0.0, 1.0) * (n_med > 0.62))[:, :, None] * 0.55
    save_pack("boss_titan", alb, h, rgh, 5.2, emit)

    # 8. Kitsune Crimson-Ivory Silk Brocade & Spirit Flame (Fox)
    wave_k = np.sin(xx * math.tau * 8.0 + np.sin(yy * math.tau * 4.0) * 1.5) * 0.5 + 0.5
    petal_k = np.clip(np.cos(xx * math.tau * 6.0) * np.cos(yy * math.tau * 6.0), 0.0, 1.0) ** 3.0
    brocade = np.clip(wave_k * 0.45 + petal_k * 0.85, 0.0, 1.0)
    h = 0.40 + brocade * 0.35 + n_fine * 0.12
    alb = _mix(_c((0.68, 0.08, 0.20)), _c((0.96, 0.88, 0.90)), (yy * 2.0 % 1.0 > 0.52).astype(np.float32) * 0.85)
    alb = _mix(alb, _c((0.98, 0.76, 0.32)), (brocade > 0.58).astype(np.float32) * 0.9)
    rgh = np.clip(0.58 - (brocade > 0.58).astype(np.float32) * 0.30 + n_fine * 0.12, 0.20, 0.84)
    emit = _c((1.0, 0.28, 0.62)) * (petal_k > 0.48).astype(np.float32)[:, :, None] * 0.85
    save_pack("boss_fox", alb, h, rgh, 3.2, emit)

    # 9. Silver Gothic Duelist Fencing Coat (Duelist)
    weave = (np.sin(xx * math.tau * 36.0) * np.sin(yy * math.tau * 36.0)) * 0.5 + 0.5
    lace = np.clip(np.sin(xx * math.tau * 6.0) * np.sin(yy * math.tau * 12.0), 0.0, 1.0) ** 2.5
    trim_band = (np.abs((yy * 3.0) % 1.0 - 0.12) < 0.06).astype(np.float32)
    h = 0.42 + weave * 0.14 + lace * 0.28 + trim_band * 0.24
    alb = _mix(_c((0.08, 0.09, 0.18)), _c((0.18, 0.20, 0.36)), weave * 0.6 + n_fine * 0.4)
    alb = _mix(alb, _c((0.86, 0.88, 0.98)), np.clip(lace + trim_band, 0.0, 1.0) * 0.9)
    rgh = np.clip(0.52 - trim_band * 0.30 - lace * 0.20, 0.16, 0.82)
    emit = _c((0.78, 0.30, 1.0)) * (trim_band * (lace > 0.2))[:, :, None] * 0.9
    save_pack("boss_duelist", alb, h, rgh, 3.4, emit)

    # 10. Wave-9C: Organic Overlapping Dragon Scales (Volcanic Dragon & Storm Raijin — ZERO glowing wireframe grid!)
    warp_u = (n_med - 0.5) * 0.24
    warp_v = (n_fine - 0.5) * 0.18
    sc_u = ((xx + warp_u) * 20.0 + (np.floor((yy + warp_v) * 20.0) % 2) * 0.5) % 1.0 - 0.5
    sc_v = ((yy + warp_v) * 20.0) % 1.0
    sc_d = np.sqrt(sc_u * sc_u * 2.2 + (sc_v * 0.90) ** 2)
    scale_h = np.clip(1.0 - sc_d * 1.18, 0.0, 1.0) ** 0.72
    scale_seam = np.clip(1.0 - scale_h * 4.2, 0.0, 1.0)
    # Matte dark organic crevices instead of bright neon wireframe seams!
    alb_d = _mix(_c((0.05, 0.03, 0.04)), _c((0.28, 0.06, 0.05)), scale_h * 0.86 + n_fine * 0.14)
    alb_d = _mix(_c((0.02, 0.01, 0.02)), alb_d, np.clip(1.0 - scale_seam * 0.85, 0.15, 1.0))
    rgh_d = np.clip(0.46 - scale_h * 0.14 + scale_seam * 0.28 + n_fine * 0.10, 0.26, 0.88)
    em_d = _c((0.95, 0.28, 0.05)) * (np.clip(1.0 - sc_d * 2.5, 0.0, 1.0) * (n_med > 0.72))[:, :, None] * 0.28
    save_pack("boss_dragon", alb_d, scale_h + n_fine * 0.12, rgh_d, 5.8, em_d)
    # Thunder Storm Dragon: Deep indigo-obsidian layered armor scales, subtle slate-blue ridge highlights (no cyan grid!)
    alb_s = _mix(_c((0.04, 0.05, 0.10)), _c((0.14, 0.18, 0.34)), scale_h * 0.84 + n_fine * 0.16)
    alb_s = _mix(alb_s, _c((0.28, 0.36, 0.56)), np.clip((scale_h - 0.55) * 2.2, 0.0, 1.0) * 0.45)
    alb_s = _mix(_c((0.02, 0.02, 0.05)), alb_s, np.clip(1.0 - scale_seam * 0.88, 0.12, 1.0))
    em_s = np.zeros_like(alb_s)
    save_pack("boss_storm", alb_s, scale_h + n_fine * 0.12, rgh_d, 5.8, em_s)

    # 11. Crystal Mirror Gown (Empress) & Abyssal Chitin (Arachnid) & Eldritch Gold-Void
    crk_i, id_i = voronoi_cracks(sz, 14, seed=808)
    alb_e = _mix(_c((0.12, 0.26, 0.48)), _c((0.76, 0.94, 1.0)), id_i * 0.7 + crk_i * 0.3)
    em_e = _c((0.44, 0.92, 1.0)) * np.clip(1.0 - crk_i * 6.0, 0.0, 1.0)[:, :, None] * 0.9
    save_pack("boss_empress", alb_e, crk_i * 0.7 + id_i * 0.3, np.clip(0.18 + n_fine * 0.14, 0.08, 0.45), 4.6, em_e)

    alb_a = _mix(_c((0.06, 0.02, 0.09)), _c((0.22, 0.07, 0.26)), scale_h * 0.82 + n_fine * 0.18)
    alb_a = _mix(_c((0.02, 0.01, 0.04)), alb_a, np.clip(1.0 - scale_seam * 0.82, 0.18, 1.0))
    em_a = _c((0.92, 0.16, 0.48)) * (np.clip(1.0 - sc_d * 2.4, 0.0, 1.0) * (n_med > 0.74))[:, :, None] * 0.32
    save_pack("boss_arachnid", alb_a, scale_h * 0.85 + n_fine * 0.15, np.clip(0.36 + n_fine * 0.15, 0.22, 0.72), 5.0, em_a)

    # 12. Compact 512x512 Brushed Ornate Boss Gold & Cosmic Eldritch Filigree
    br_g = np.sin(yy * math.tau * 36.0 + n_fine * 4.0) * 0.5 + 0.5
    tr_g = np.abs(np.sin(xx * math.tau * 8.0)) * np.abs(np.sin(yy * math.tau * 8.0))
    save_pack("boss_gold", _mix(_c((0.56, 0.40, 0.12)), _c((0.98, 0.80, 0.30)), br_g * 0.5 + (tr_g > 0.65).astype(np.float32) * 0.5),
              0.50 + br_g * 0.18 + (tr_g > 0.65).astype(np.float32) * 0.32, np.clip(0.22 + n_fine * 0.08, 0.10, 0.42), 3.6)

    alb_el = _mix(_c((0.06, 0.03, 0.14)), _c((0.20, 0.08, 0.34)), n_med * 0.6 + crk * 0.4)
    em_el = _c((0.88, 0.20, 0.62)) * np.clip(1.0 - crk * 6.2, 0.0, 1.0)[:, :, None] * 1.1
    save_pack("boss_eldritch", alb_el, crk * 0.75 + n_fine * 0.25, np.clip(0.32 + n_fine * 0.14, 0.16, 0.68), 4.6, em_el)


# ==============================================================================
# MAP PBR PACKS (1024x1024 high-craft architectural masonry, roofs, wood, rocks!)
# ==============================================================================
def gen_map_textures(sz=1024):
    xx, yy = _grid_uv(sz)
    n_lo = fbm(sz, (4, 8, 16), (0.50, 0.30, 0.20), seed=11)
    n_hi = fbm(sz, (16, 32, 64, 128), (0.40, 0.30, 0.20, 0.10), seed=22)

    # 1. Carved Ashlar Temple Stone + Brass Inlay (Map 0 Observatory & Map 5 Ruins)
    rows = 8.0
    cols = 4.0
    row_i = np.floor(yy * rows)
    bx = (xx * cols + (row_i % 2) * 0.5) % 1.0
    by = (yy * rows) % 1.0
    mortar = np.minimum(np.minimum(bx, 1.0 - bx) * 2.0, np.minimum(by, 1.0 - by))
    stone_mask = np.clip(mortar * 16.0, 0.0, 1.0)
    block_var = ((row_i * 13 + np.floor(xx * cols + (row_i % 2) * 0.5) * 7) % 19) / 19.0
    chip = n_hi * 0.24 + n_lo * 0.16
    h_st = stone_mask * (0.62 + 0.16 * block_var) + chip * 0.22
    # Observatory Dark Slate-Blue Masonry
    alb_obs = _mix(_c((0.06, 0.08, 0.13)), _c((0.24, 0.30, 0.42)), stone_mask * (0.45 + 0.35 * block_var + 0.20 * n_hi))
    rgh_obs = np.clip(0.54 + (1.0 - stone_mask) * 0.32 + (n_hi - 0.5) * 0.20, 0.28, 0.94)
    save_pack("map_obs_stone", alb_obs, h_st, rgh_obs, 4.8)

    # Mossy Shrine Stone (Map 1 Sakura & Map 4 Maple)
    moss = np.clip((n_lo - 0.54) * 3.8 + (1.0 - stone_mask) * 0.65, 0.0, 1.0)
    alb_sh = _mix(_c((0.10, 0.10, 0.12)), _c((0.36, 0.34, 0.36)), stone_mask * (0.50 + 0.30 * block_var + 0.20 * n_hi))
    alb_sh = _mix(alb_sh, _c((0.14, 0.26, 0.14)), moss * 0.72)
    rgh_sh = np.clip(0.68 + moss * 0.22 + (n_hi - 0.5) * 0.16, 0.38, 0.96)
    save_pack("map_shrine_stone", alb_sh, h_st + moss * 0.08, rgh_sh, 5.0)

    # 2. Curved Japanese Kawara Roof Tiles (Map 1 Sakura & Map 4 Maple)
    tx = (xx * 24.0) % 1.0
    ty = (yy * 12.0) % 1.0
    ridge = np.cos((tx - 0.5) * math.tau) * 0.5 + 0.5
    lap = np.clip(ty * 1.15, 0.0, 1.0) * (ty > 0.08).astype(np.float32)
    h_rf = ridge * 0.58 + lap * 0.34 + n_hi * 0.08
    alb_rf = _mix(_c((0.06, 0.07, 0.11)), _c((0.20, 0.24, 0.32)), ridge * 0.55 + lap * 0.30 + n_hi * 0.15)
    rgh_rf = np.clip(0.36 + (1.0 - ridge) * 0.26 + n_hi * 0.12, 0.18, 0.76)
    save_pack("map_pagoda_roof", alb_rf, h_rf, rgh_rf, 5.6)

    # 3. Vermilion Lacquered Timber Wood Grain (Torii & Pavilion Pillars)
    grain = np.sin(xx * math.tau * 22.0 + n_lo * 12.0) * 0.5 + 0.5
    planks = np.clip(np.abs(np.sin(xx * math.tau * 4.0)) * 14.0, 0.0, 1.0)
    h_wd = planks * 0.45 + grain * 0.35 + n_hi * 0.20
    alb_wd = _mix(_c((0.36, 0.05, 0.04)), _c((0.76, 0.13, 0.09)), grain * 0.55 + planks * 0.35 + n_hi * 0.10)
    rgh_wd = np.clip(0.34 + (1.0 - planks) * 0.32 + n_hi * 0.14, 0.18, 0.76)
    save_pack("map_lacquer_wood", alb_wd, h_wd, rgh_wd, 3.8)

    # 4. Wet Volcanic Obsidian & Magma Fissures (Map 3 — Ref #1 DMC5)
    crk_v, id_v = voronoi_cracks(sz, 14, seed=44)
    lava_m = np.clip(1.0 - crk_v * 5.8, 0.0, 1.0) * np.clip((n_lo - 0.34) * 3.0, 0.0, 1.0)
    h_vol = np.clip(crk_v * 2.2, 0.0, 1.0) * (0.55 + 0.25 * id_v) + n_hi * 0.28
    alb_vol = _mix(_c((0.04, 0.04, 0.06)), _c((0.18, 0.17, 0.22)), n_hi * 0.55 + id_v * 0.45)
    alb_vol = _mix(alb_vol, _c((1.0, 0.26, 0.14)), lava_m * 0.85)
    rgh_vol = np.clip(0.24 + (1.0 - n_lo) * 0.36 - lava_m * 0.18, 0.10, 0.76)
    em_vol = _c((1.0, 0.28, 0.16)) * (lava_m ** 1.3)[:, :, None] * 1.35
    save_pack("map_volcanic_rock", alb_vol, h_vol, rgh_vol, 5.8, em_vol)

    # 5. Celestial Astral Ice Marble (Map 2 — Ref #5 Mirror Moon)
    crk_m, id_m = voronoi_cracks(sz, 12, seed=55)
    vein_m = np.clip(1.0 - np.abs(n_lo - 0.5) * 14.0, 0.0, 1.0)
    h_ice = crk_m * 0.48 + n_hi * 0.32 + vein_m * 0.20
    alb_ice = _mix(_c((0.09, 0.18, 0.36)), _c((0.52, 0.78, 0.96)), n_lo * 0.5 + id_m * 0.35 + vein_m * 0.15)
    alb_ice = _mix(alb_ice, _c((0.88, 0.96, 1.0)), vein_m * 0.65)
    rgh_ice = np.clip(0.16 + n_hi * 0.18, 0.08, 0.45)
    em_ice = _c((0.36, 0.86, 1.0)) * (vein_m * (1.0 - crk_m))[:, :, None] * 0.85
    save_pack("map_astral_marble", alb_ice, h_ice, rgh_ice, 4.4, em_ice)

    # 6. Shattered-Planet Turquoise Runic Basalt (Map 5 — Ref #4)
    crk_p, id_p = voronoi_cracks(sz, 11, seed=66)
    rift_p = np.clip(1.0 - crk_p * 5.2, 0.0, 1.0) * (n_lo > 0.38)
    h_pl = stone_mask * 0.42 + crk_p * 0.36 + n_hi * 0.22
    alb_pl = _mix(_c((0.07, 0.11, 0.17)), _c((0.24, 0.34, 0.44)), (n_hi * 0.5 + id_p * 0.5) * stone_mask)
    alb_pl = _mix(alb_pl, _c((0.18, 0.90, 0.98)), rift_p * 0.82)
    rgh_pl = np.clip(0.62 - rift_p * 0.45 + n_hi * 0.18, 0.16, 0.92)
    em_pl = _c((0.16, 0.92, 1.0)) * (rift_p ** 1.4)[:, :, None] * 1.15
    save_pack("map_planet_ruin", alb_pl, h_pl, rgh_pl, 5.4, em_pl)

    # 7. Snowstorm Alpine Granite & Frost Crust (Map 6 — Ref #6)
    crk_s, id_s = voronoi_cracks(sz, 12, seed=77)
    snow_mask = np.clip((n_lo - 0.44) * 3.6 + (yy < 0.48).astype(np.float32) * 0.22, 0.0, 1.0)
    h_sn = crk_s * 0.55 + n_hi * 0.30 + snow_mask * 0.15
    alb_sn = _mix(_c((0.10, 0.13, 0.20)), _c((0.28, 0.33, 0.44)), crk_s * 0.6 + id_s * 0.4)
    alb_sn = _mix(alb_sn, _c((0.86, 0.92, 0.99)), snow_mask * 0.92)
    rgh_sn = np.clip(0.72 - snow_mask * 0.22 + n_hi * 0.16, 0.28, 0.94)
    save_pack("map_snow_rock", alb_sn, h_sn, rgh_sn, 5.5)

    # 8. Gilded Astrolabe Bronze & Carved Trim (All Maps Accent)
    brushed = np.sin(yy * math.tau * 48.0 + n_hi * 4.0) * 0.5 + 0.5
    trim_g = np.abs(np.sin(xx * math.tau * 8.0)) * np.abs(np.sin(yy * math.tau * 8.0))
    h_au = 0.50 + brushed * 0.18 + (trim_g > 0.65).astype(np.float32) * 0.32
    alb_au = _mix(_c((0.58, 0.42, 0.14)), _c((0.98, 0.80, 0.32)), brushed * 0.5 + (trim_g > 0.65).astype(np.float32) * 0.5)
    rgh_au = np.clip(0.24 - (trim_g > 0.65).astype(np.float32) * 0.08 + n_hi * 0.08, 0.12, 0.46)
    save_pack("map_gilded_bronze", alb_au, h_au, rgh_au, 3.6)

    # 9. Gnarled Tree Bark (Sakura & Maple Trunks)
    bark_f = np.sin(xx * math.tau * 18.0 + n_lo * 10.0) * 0.5 + 0.5
    h_bk = bark_f * 0.62 + n_hi * 0.38
    alb_bk = _mix(_c((0.08, 0.06, 0.07)), _c((0.24, 0.17, 0.16)), bark_f * 0.65 + n_hi * 0.35)
    rgh_bk = np.clip(0.80 + n_hi * 0.14, 0.65, 0.98)
    save_pack("map_tree_bark", alb_bk, h_bk, rgh_bk, 5.2)


def gen_foliage_cards(sz=512):
    """Wave-14B: Crisp 512x512 RGBA alpha-cutout foliage cards for anime sakura, maple, and snow-pine crowns."""
    from PIL import ImageDraw
    os.makedirs(OUT_DIR, exist_ok=True)
    rng = np.random.default_rng(1402)

    # 1. Sakura Blossom Cluster Card (~30 overlapping 5-petal cherry blossoms + delicate twigs)
    sak = Image.new("RGBA", (sz, sz), (0, 0, 0, 0))
    dr = ImageDraw.Draw(sak)
    cx, cy = sz * 0.5, sz * 0.5
    for _ in range(7):
        ang = rng.uniform(0, math.tau)
        ln = rng.uniform(sz * 0.18, sz * 0.36)
        dr.line((cx, cy + sz * 0.08, cx + math.cos(ang) * ln, cy + math.sin(ang) * ln), fill=(68, 42, 44, 255), width=max(2, sz // 96))
    for i in range(34):
        rad_d = rng.uniform(0.0, sz * 0.34)
        a_d = rng.uniform(0, math.tau)
        bx = cx + math.cos(a_d) * rad_d
        by = cy + math.sin(a_d) * rad_d * 0.88
        pr = rng.uniform(sz * 0.055, sz * 0.092)
        rot0 = rng.uniform(0, math.tau)
        tone = rng.uniform(0.0, 1.0)
        p_col = (int(242 + 13 * tone), int(158 + 68 * tone), int(192 + 48 * tone), 255)
        inner_col = (245, 118, 162, 255)
        for pk in range(5):
            pa = rot0 + pk * math.tau / 5.0
            px = bx + math.cos(pa) * pr * 0.62
            py = by + math.sin(pa) * pr * 0.62
            r_x = pr * 0.52
            r_y = pr * 0.44
            dr.ellipse((px - r_x, py - r_y, px + r_x, py + r_y), fill=p_col)
        dr.ellipse((bx - pr * 0.22, by - pr * 0.22, bx + pr * 0.22, by + pr * 0.22), fill=inner_col)
        dr.ellipse((bx - pr * 0.10, by - pr * 0.10, bx + pr * 0.10, by + pr * 0.10), fill=(255, 224, 152, 255))
    sak.save(os.path.join(OUT_DIR, "foliage_sakura_card.png"))

    # 2. Japanese Maple Leaf Cluster Card (~24 serrated 5-lobed autumn leaves with central veins)
    mpl = Image.new("RGBA", (sz, sz), (0, 0, 0, 0))
    dm = ImageDraw.Draw(mpl)
    for _ in range(6):
        ang = rng.uniform(0, math.tau)
        ln = rng.uniform(sz * 0.16, sz * 0.34)
        dm.line((cx, cy + sz * 0.06, cx + math.cos(ang) * ln, cy + math.sin(ang) * ln), fill=(62, 34, 24, 255), width=max(2, sz // 104))
    pal_m = [(222, 46, 32), (242, 92, 28), (248, 154, 34), (196, 28, 36), (255, 198, 52)]
    for i in range(26):
        rad_d = rng.uniform(0.0, sz * 0.33)
        a_d = rng.uniform(0, math.tau)
        lx = cx + math.cos(a_d) * rad_d
        ly = cy + math.sin(a_d) * rad_d * 0.90
        lr = rng.uniform(sz * 0.075, sz * 0.125)
        rot0 = rng.uniform(0, math.tau)
        base_c = pal_m[int(rng.integers(0, len(pal_m)))]
        pts = []
        lobe_angles = [-2.05, -1.55, -1.10, -0.58, 0.0, 0.58, 1.10, 1.55, 2.05]
        lobe_lens = [0.58, 0.30, 0.86, 0.34, 1.05, 0.34, 0.86, 0.30, 0.58]
        for la, ll in zip(lobe_angles, lobe_lens):
            aa = rot0 + la
            pts.append((lx + math.cos(aa) * lr * ll, ly + math.sin(aa) * lr * ll))
        pts.append((lx - math.cos(rot0) * lr * 0.22, ly - math.sin(rot0) * lr * 0.22))
        dm.polygon(pts, fill=base_c + (255,))
        vc = (min(255, base_c[0] + 28), min(255, base_c[1] + 28), min(255, base_c[2] + 18), 255)
        for la in (-1.10, 0.0, 1.10):
            aa = rot0 + la
            dm.line((lx, ly, lx + math.cos(aa) * lr * 0.72, ly + math.sin(aa) * lr * 0.72), fill=vc, width=max(1, sz // 256))
    mpl.save(os.path.join(OUT_DIR, "foliage_maple_card.png"))

    # 3. Alpine Snow-Dusted Pine Bough Card (fanning needle fronds + frost tips)
    pin = Image.new("RGBA", (sz, sz), (0, 0, 0, 0))
    dp = ImageDraw.Draw(pin)
    for b_i in range(9):
        ba = math.pi * 0.5 + (b_i - 4.0) * 0.34
        bx0 = cx + (b_i - 4.0) * sz * 0.032
        by0 = sz * 0.78
        blen = sz * rng.uniform(0.36, 0.56)
        bx1 = bx0 + math.cos(ba) * blen * 0.85
        by1 = by0 - math.sin(ba) * blen * 0.92
        dp.line((bx0, by0, bx1, by1), fill=(48, 36, 30, 255), width=max(3, sz // 80))
        steps = 22
        for st in range(2, steps):
            u = st / float(steps)
            sx_p = bx0 + (bx1 - bx0) * u
            sy_p = by0 + (by1 - by0) * u
            nlen = sz * (0.095 * (1.0 - 0.55 * u))
            for side in (-1.0, 1.0):
                na = ba + side * rng.uniform(0.68, 1.02)
                nx_p = sx_p + math.cos(na) * nlen
                ny_p = sy_p - math.sin(na) * nlen
                frost = rng.random() < (0.28 + 0.42 * u)
                nc = (212, 228, 244, 255) if frost else (int(26 + 22 * u), int(58 + 38 * u), int(66 + 34 * u), 255)
                dp.line((sx_p, sy_p, nx_p, ny_p), fill=nc, width=max(3, sz // 92))
    pin.save(os.path.join(OUT_DIR, "foliage_pine_card.png"))


def generate_all():
    gen_boss_textures(512)
    gen_map_textures(1024)
    gen_foliage_cards(512)
    files = sorted(os.listdir(OUT_DIR))
    print(f"GENERATED {len(files)} PBR + Foliage Card texture files in {OUT_DIR}")


if __name__ == "__main__":
    generate_all()
