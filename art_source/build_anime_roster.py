"""Sculpt & Cycles-bake 4 genuinely distinct high-polygon (~24k-32k tris each) 3D Anime playable
characters in Blender 4.3.2, all rigged cleanly to the exact StarWarden skeleton:
  1. AnimeHeroine  -> Kiếm Tiên Tuyết Nguyệt (Refined Jingliu-inspired flowing split-skirt dress & silver moon hair)
  2. HeroRonin     -> Huyết Kiếm / Ma Hoàng (Athletic MALE anime swordsman in high-collar open trenchcoat & spiky swept hair)
  3. HeroValkyrie  -> Thiên Vũ / Thiên Dực (Armored cyber-fantasy Valkyrie Seraph with lush high twin-tails & winged plate)
  4. HeroShadow    -> Ảnh Sát / Viêm Vương (Agile wolf-cut Shinobi assassin with oversized billowing scarf & cropped jacket)
"""
import json
import math
import sys
from math import cos, sin, pi, tau, exp
from pathlib import Path

import bpy
from mathutils import Vector as V

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))
import atelier
from atelier import Form, paint, mix, curve, GOLD, BRASS, IVORY, SKY, INK, ICE, MOON, NIGHT, WINE, COAL

ARGS = sys.argv[sys.argv.index("--") + 1:]
WORK = Path(ARGS[0])
OUT_DIR = Path(ARGS[1])
ONLY = set(ARGS[2:]) if len(ARGS) > 2 else {"AnimeHeroine", "HeroRonin", "HeroValkyrie", "HeroShadow"}

SKIN = "ffe0cc"
SKIN_SHADE = "f5c4ae"
SILK_DARK = "131d3d"
SILK_MID = "22396e"
WHITE_SILK = "f4f7ff"
HAIR_BASE = "e4eeff"
HAIR_TIP = "7ddaff"
STOCKING = "161930"
OBSIDIAN = "151321"
CRIMSON = "9c1832"
SILVER = "dce6f7"
PLATINUM = "eef4ff"
AZURE = "255299"


def add_standard_weapons_and_hands(f):
    atelier.glove(f, "grip_R", 1)
    for k in ("single", "twin_left", "twin_right"):
        atelier.blade(f, k)
    f.group = "twin_left"
    atelier.glove(f, "grip_L", -1)
    f.group = "free_hand"
    atelier.glove(f, "hand_L", -1, True)
    f.group = "body"


def add_neck(f, radius_scale=1.0, skin_col=SKIN, choker_col=SILK_DARK, with_choker=True):
    segs = 36
    neck_profile = [
        (0.41, 0.132 * radius_scale, 0.096 * radius_scale, -0.004, skin_col),
        (0.46, 0.148 * radius_scale, 0.092 * radius_scale,  0.000, skin_col),
        (0.51, 0.136 * radius_scale, 0.078 * radius_scale,  0.003, skin_col),
        (0.545, 0.058 * radius_scale, 0.055 * radius_scale,  0.002, skin_col),
        (0.61, 0.049 * radius_scale, 0.048 * radius_scale,  0.000, skin_col),
        (0.71, 0.046 * radius_scale, 0.045 * radius_scale, -0.004, skin_col),
    ]
    n_rows = []
    for y, rx, rz, z_off, col in neck_profile:
        n_rows.append([(V((rx * sin(tau * i / segs), y, z_off - rz * cos(tau * i / segs))), col) for i in range(segs)])
    f.patch("spine", "skin", n_rows, cap=False, flip=True)
    if with_choker:
        ch_rows = []
        for y, r, c in [(0.558, 0.056 * radius_scale, GOLD), (0.574, 0.058 * radius_scale, choker_col), (0.592, 0.056 * radius_scale, GOLD)]:
            ch_rows.append([(V((r * sin(tau * i / 28), y, 0.002 - r * cos(tau * i / 28))), c) for i in range(28)])
        f.patch("spine", "silk", ch_rows, cap=False, flip=True)
        f.gem("spine", (0, 0.574, -0.060 * radius_scale), (0.013, 0.023, 0.008), SKY)


def add_flowing_coattails(f, joints, dark_c, mid_c, lining_c, trim_c, gem_c, length=1.24, width_scale=1.0, count_range=range(-2, 3)):
    for idx_h in count_range:
        hb = "hem" + str(idx_h + 2)
        h_path = [
            (idx_h * 0.050, -0.42, -0.04 + 0.016 * abs(idx_h)),
            (idx_h * 0.098, -0.42 - 0.28 * length, 0.06 + 0.020 * abs(idx_h)),
            (idx_h * 0.142, -0.42 - 0.54 * length, 0.17 + 0.024 * abs(idx_h)),
            (idx_h * 0.175, -0.42 - 0.80 * length + 0.08 * abs(idx_h), 0.24 + 0.028 * abs(idx_h)),
        ]
        h_rows = []
        for j in range(13):
            t = j / 12.0
            ctr = curve(h_path, t)
            hw = (0.056 + 0.040 * sin(t * pi * 0.82) - 0.052 * (t ** 5.0)) * width_scale
            row = []
            for sign in (1, -1):
                for k in range(-5, 6):
                    u = -sign * k / 5.0
                    fold = (0.007 + 0.009 * t) * sin(5.6 * u + 2.0 * t + idx_h) + 0.011 * u * u
                    pt = ctr + V((u * hw, 0.05 * (t ** 4) * abs(u), fold + sign * 0.004))
                    c = (dark_c if k % 3 else mid_c) if sign > 0 else lining_c
                    if abs(k) == 5 or j == 12:
                        c = trim_c
                    elif abs(k) == 4 or j == 11:
                        c = gem_c if (j == 11 and abs(k) <= 2) else BRASS
                    row.append((pt, c))
            h_rows.append(row)
        f.patch(hb, "silk", h_rows)
        f.gem(hb, h_rows[9][5][0] + V((0, 0, 0.016)), (0.012, 0.052, 0.008), trim_c)
        f.gem(hb, h_rows[9][5][0] + V((0, 0, 0.022)), (0.007, 0.036, 0.005), gem_c)


# ==============================================================================
# MODEL 1: AnimeHeroine — Refined Jingliu-inspired Flowing Swordstress
# ==============================================================================
def sculpt_celestial_heroine(groups, joints):
    groups["body"] = []
    groups["free_hand"] = []
    f = Form(groups, joints)
    atelier.portrait(f, False)

    # Sweeping crescent hair ornament & asymmetrical framing cheek locks
    f.loop("head", (0.095, 0.132, -0.015), 0.036, 0.006, GOLD, 20)
    f.gem("head", (0.095, 0.132, -0.020), (0.012, 0.028, 0.008), SKY)
    f.stroke("head", [(0.008, 0.162, -0.015), (0.052, 0.236, -0.068), (-0.018, 0.262, -0.105)],
             0.013, HAIR_BASE, SKY, 10, 6, 0.40, slot="hair", taper=0.05)
    for s in (-1, 1):
        b_lock = "lock" + str(int(s > 0))
        off = f.origin("head") - f.origin(b_lock)
        for k in range(2):
            ctrl = [
                V((s * (0.096 + 0.016 * k), 0.090 - 0.008 * k, -0.068 + 0.015 * k)) + off,
                V((s * (0.140 + 0.014 * k), -0.032 - 0.015 * k, -0.088 + 0.018 * k)) + off,
                V((s * (0.118 + 0.012 * k), -0.20 - 0.03 * k, -0.072 + 0.015 * k)) + off,
                V((s * (0.102 + 0.018 * k), -0.38 - 0.04 * k, -0.038 + 0.018 * k)) + off,
            ]
            f.stroke(b_lock, ctrl, 0.031 - 0.005 * k, HAIR_BASE, HAIR_TIP, 12, 8, 0.34, slot="hair", taper=0.04)

    # Lush waist-length feathered silver-moon hair cascade
    f.joint("cascade", "pony", (0, -0.094, 0.194))
    f.joint("cascade_end", "cascade", (0, -0.168, 0.065))
    hair_rows = []
    h_cols, h_rings = 28, 16
    for i in range(h_rings):
        t = i / float(h_rings - 1)
        yc = 0.06 - 0.92 * t
        zc = 0.04 + 0.23 * sin(t * pi * 0.62) + 0.07 * t
        half_w = (0.135 + 0.145 * sin(t * pi * 0.72)) * (1.0 - 0.24 * (t ** 3.0))
        a_w = min(1.0, max(0.0, (t - 0.24) * 3.0))
        h_w = min(1.0, max(0.0, (t - 0.60) * 3.0))
        wt = {"pony": 1.0 - a_w, "cascade": a_w - h_w, "cascade_end": h_w}
        tint_c = mix(paint(HAIR_BASE), paint(HAIR_TIP), t ** 1.35)
        row = []
        for sign in (1, -1):
            for c_i in range(h_cols):
                u = (c_i / float(h_cols - 1) * 2.0 - 1.0) * sign
                lock_wave = 0.018 * cos(u * 15.0) * (0.3 + 0.7 * t)
                tip_dip = -0.12 * (t ** 1.9) * (1.0 - 0.65 * u * u) - 0.08 * (t ** 2.2) * abs(sin(u * 9.5))
                row.append((V((u * half_w, yc + tip_dip, zc - 0.055 * (1.0 - u * u) + lock_wave + sign * (0.015 * (1.0 - 0.70 * t)))), tint_c, (u * 0.45, t - 0.5), wt))
        hair_rows.append(row)
    f.patch("pony", "hair", hair_rows, wrap=True, cap=False, flip=False)
    for j in range(-3, 4):
        u = j / 3.0
        ctrl = [(0.04 * u, 0.055, 0.03), (0.14 * u, 0.06 - 0.03 * abs(u), 0.17), (0.22 * u, -0.34, 0.27), (0.25 * u, -0.84 + 0.08 * abs(u), 0.30)]
        path, radii, weights = [], [], []
        for i in range(15):
            t = i / 14.0
            path.append(curve(ctrl, t))
            w = (0.046 - 0.004 * abs(j)) * (0.65 + 0.42 * sin(pi * t)) * (1.0 - 0.92 * t ** 4.0)
            radii.append((w, w * 0.38))
            a_w = min(1.0, max(0.0, (t - 0.24) * 3.0))
            h_w = min(1.0, max(0.0, (t - 0.60) * 3.0))
            weights.append({"pony": 1.0 - a_w, "cascade": a_w - h_w, "cascade_end": h_w})
        f.tube("pony", path, radii, HAIR_BASE, 8, "hair", V((1, 0, 0)), HAIR_TIP, weights, 0.04)

    add_neck(f, 0.96, SKIN, SILK_DARK, True)

    # Refined Sleek Oriental-Fantasy Split Cheongsam Bodice (smooth silhouette, diagonal gold embroidery!)
    segs = 40
    torso_profile = [
        (-0.07, 0.142, 0.106,  0.000, SILK_DARK),
        ( 0.00, 0.135, 0.102,  0.000, SILK_DARK),
        ( 0.06, 0.114, 0.088,  0.002, GOLD),
        ( 0.13, 0.098, 0.076,  0.004, SILK_DARK),
        ( 0.20, 0.094, 0.073,  0.004, SILK_MID),
        ( 0.27, 0.115, 0.092,  0.000, SILK_MID),
        ( 0.33, 0.142, 0.120, -0.015, WHITE_SILK),
        ( 0.38, 0.154, 0.136, -0.024, WHITE_SILK),
        ( 0.43, 0.146, 0.114, -0.012, SILK_MID),
        ( 0.465, 0.144, 0.094, -0.002, GOLD),
    ]
    t_rows = []
    for y, rx, rz, z_off, base_c in torso_profile:
        row = []
        for i in range(segs):
            a = tau * i / segs
            sx, cz = sin(a), -cos(a)
            px = rx * sx
            pz = z_off - rz * cos(a)
            if cz > 0.10 and 0.26 <= y <= 0.46:
                bust_h = exp(-((y - 0.375) / 0.058) ** 2)
                bust_x = exp(-((abs(px) - 0.060) / 0.046) ** 2)
                valley = 0.015 * exp(-(px / 0.024) ** 2) * bust_h
                pz -= (0.044 * bust_h * bust_x - valley) * cz
            diag = (y - 0.25) - 0.42 * sx
            col = base_c
            if cz > 0.15:
                if abs(diag) < 0.022:
                    col = GOLD
                elif diag > 0.022:
                    col = WHITE_SILK if y > 0.22 else SILK_MID
                else:
                    col = SILK_DARK
            else:
                col = SILK_DARK if abs(sx) < 0.78 else SILK_MID
            row.append((V((px, y, pz)), col))
        t_rows.append(row)
    f.patch("spine", "silk", t_rows, cap=False, flip=True)

    # Graceful flowing asymmetrical side-slit skirt (Jingliu silhouette!)
    skirt_rows = []
    s_segs = 56
    for k in range(11):
        t = k / 10.0
        y = 0.072 - 0.36 * t
        rx = 0.120 + 0.155 * (t ** 1.18)
        rz = 0.095 + 0.142 * (t ** 1.18)
        row = []
        for i in range(s_segs):
            a = tau * i / s_segs
            sx, cz = sin(a), -cos(a)
            slit = max(0.0, cz * 0.75 + sx * 0.45)
            hem_lift = 0.17 * (slit ** 1.4) * (t ** 1.25)
            wave = 1.0 + 0.042 * t * cos(10 * a)
            c = GOLD if k == 10 else (SKY if k == 9 and i % 4 == 0 else (WHITE_SILK if cz > 0.25 else SILK_DARK))
            row.append((V((rx * wave * sx, y + hem_lift, -rz * wave * cos(a) + 0.018 * t)), c))
        skirt_rows.append(row)
    f.patch("spine", "silk", skirt_rows, cap=False, flip=False)

    f.gem("spine", (0, 0.33, -0.154), (0.015, 0.032, 0.010), SKY)
    add_flowing_coattails(f, joints, SILK_DARK, SILK_MID, WHITE_SILK, GOLD, SKY, 1.32, 1.08)
    if "scarf" in joints:
        for s in (-1, 1):
            ctrl = [(s * 0.055, 0.0, 0.08), (s * 0.18, -0.22, 0.22), (s * 0.29, -0.58, 0.34), (s * 0.36, -0.96, 0.42)]
            f.stroke("scarf", ctrl, 0.034, WHITE_SILK, SKY, 12, 6, 0.13, slot="silk", taper=0.20)
    for idx_r in (0, 1):
        rb = "ribbon" + str(idx_r)
        if rb in joints:
            s = -1 if idx_r == 0 else 1
            ctrl = [(s * 0.02, 0, 0.08), (s * 0.12, -0.24, 0.20), (s * 0.20, -0.52, 0.30), (s * 0.26, -0.82, 0.38)]
            f.stroke(rb, ctrl, 0.026, WHITE_SILK, SKY, 10, 6, 0.13, slot="silk", taper=0.16)

    for s in (-1, 1):
        suf = "_L" if s < 0 else "_R"
        arm_b, elb_b = "arm" + suf, "elbow" + suf
        f.oval(arm_b, (0, 0.005, 0), (0.052, 0.050, 0.050), SKIN, 18, 8, slot="skin")
        f.tube(arm_b, [(0, 0.012, 0), (0, -0.07, 0), (0, -0.17, 0), (0, -0.26, 0), (0, -0.315, 0)],
               [0.047, 0.042, 0.038, 0.034, 0.032], SKIN, 20, "skin", tip=SKIN_SHADE)
        f.loop(arm_b, (0, -0.14, 0), 0.040, 0.004, GOLD, 20, V((1, 0, 0)), V((0, 0, 1)))
        sl_rows = []
        for k in range(10):
            t = k / 9.0
            y = 0.020 - 0.330 * t
            rad = 0.035 + 0.028 * (t ** 1.9)
            row = []
            for i in range(22):
                a = tau * i / 22
                c = GOLD if k == 9 else (WHITE_SILK if k == 0 else (SILK_DARK if -cos(a) < 0.3 else SILK_MID))
                row.append((V((rad * sin(a), y, -rad * cos(a) + 0.015 * t)), c))
            sl_rows.append(row)
        f.patch(elb_b, "silk", sl_rows, cap=False, flip=False)

    add_standard_weapons_and_hands(f)

    for s in (-1, 1):
        suf = "_L" if s < 0 else "_R"
        th_b, kn_b, ft_b = "thigh" + suf, "knee" + suf, "foot" + suf
        skin_th = []
        for y, rx, rz, col in [(0.05, 0.074, 0.078, SKIN), (-0.05, 0.077, 0.081, SKIN),
                               (-0.15, 0.071, 0.074, SKIN), (-0.25, 0.065, 0.068, SKIN_SHADE)]:
            skin_th.append([(V((rx * sin(tau * i / 24), y, -rz * cos(tau * i / 24))), col) for i in range(24)])
        f.patch(th_b, "skin", skin_th, cap=False, flip=False)
        stock = []
        for y, rx, rz, col in [(-0.235, 0.068, 0.071, GOLD), (-0.26, 0.066, 0.069, STOCKING),
                               (-0.36, 0.057, 0.059, STOCKING), (-0.46, 0.050, 0.052, STOCKING)]:
            stock.append([(V((rx * sin(tau * i / 24), y, -rz * cos(tau * i / 24))), col) for i in range(24)])
        f.patch(th_b, "silk", stock, cap=False, flip=False)
        ca_rows = []
        for y, rx, rz, col in [(0.03, 0.055, 0.058, GOLD), (-0.02, 0.054, 0.057, SILK_DARK),
                               (-0.12, 0.057, 0.061, SILK_DARK), (-0.24, 0.050, 0.053, SILK_MID), (-0.401, 0.040, 0.044, GOLD)]:
            ca_rows.append([(V((rx * sin(tau * i / 24), y, -rz * cos(tau * i / 24))), col) for i in range(24)])
        f.patch(kn_b, "steel", ca_rows, cap=False, flip=False)
        f.gem(kn_b, (0, 0.015, -0.064), (0.014, 0.040, 0.010), SKY)
        boot_rows = []
        for y, rx, rz, z0, col in [(0.025, 0.041, 0.052, 0.0, GOLD), (-0.015, 0.044, 0.075, -0.022, SILK_DARK),
                                   (-0.052, 0.046, 0.106, -0.046, SILK_MID), (-0.074, 0.044, 0.110, -0.048, BRASS)]:
            row = []
            for i in range(22):
                a = tau * i / 22
                taper = 1.0 - 0.34 * max(0.0, -cos(a))
                row.append((V((rx * taper * sin(a), y, z0 - rz * cos(a))), col))
            boot_rows.append(row)
        f.patch(ft_b, "steel", boot_rows, flip=False)


# ==============================================================================
# MODEL 2: HeroRonin — Athletic MALE Anime Swordsman (Vergil / DMC5 Trenchcoat!)
# ==============================================================================
def sculpt_male_ronin(groups, joints):
    groups["body"] = []
    groups["free_hand"] = []
    f = Form(groups, joints)
    atelier.portrait(f, False)

    f.joint("cascade", "pony", (0, -0.07, 0.14))
    f.joint("cascade_end", "cascade", (0, -0.10, 0.05))
    for j in range(-4, 5):
        u = j / 4.0
        ctrl = [
            (0.055 * u, 0.135 - 0.015 * abs(u), -0.095 + 0.02 * abs(u)),
            (0.088 * u, 0.215 - 0.022 * abs(u), -0.015 + 0.02 * abs(u)),
            (0.115 * u, 0.165 - 0.035 * abs(u),  0.115 + 0.015 * abs(u)),
            (0.105 * u, 0.025 - 0.040 * abs(u),  0.195),
        ]
        f.stroke("head", ctrl, 0.036 - 0.003 * abs(j), SILVER, HAIR_BASE, 10, 7, 0.55, slot="hair", taper=0.04)
    for j in range(-4, 5):
        u = j / 4.0
        ctrl = [(0.04 * u, 0.04, 0.02), (0.12 * u, -0.02, 0.13), (0.15 * u, -0.16, 0.17), (0.13 * u, -0.32 + 0.05 * abs(u), 0.19)]
        f.stroke("pony", ctrl, 0.038 - 0.003 * abs(j), SILVER, OBSIDIAN, 10, 6, 0.45, slot="hair", taper=0.05)
    for s in (-1, 1):
        b_lock = "lock" + str(int(s > 0))
        off = f.origin("head") - f.origin(b_lock)
        ctrl = [V((s * 0.095, 0.095, -0.062)) + off, V((s * 0.128, 0.010, -0.075)) + off, V((s * 0.108, -0.105, -0.055)) + off]
        f.stroke(b_lock, ctrl, 0.024, SILVER, HAIR_BASE, 8, 6, 0.42, slot="hair", taper=0.04)

    add_neck(f, 1.12, SKIN, OBSIDIAN, False)

    segs = 38
    torso_profile = [
        (-0.08, 0.145, 0.112, 0.000, OBSIDIAN),
        ( 0.00, 0.140, 0.108, 0.000, GOLD),
        ( 0.07, 0.134, 0.102, 0.002, OBSIDIAN),
        ( 0.16, 0.136, 0.104, 0.002, SILK_DARK),
        ( 0.26, 0.156, 0.116, -0.006, SILK_DARK),
        ( 0.36, 0.184, 0.128, -0.012, SILK_MID),
        ( 0.44, 0.192, 0.122, -0.006, SILK_DARK),
        ( 0.49, 0.175, 0.108,  0.000, GOLD),
    ]
    t_rows = []
    for y, rx, rz, z_off, base_c in torso_profile:
        row = []
        for i in range(segs):
            a = tau * i / segs
            sx, cz = sin(a), -cos(a)
            px = rx * sx
            pz = z_off - rz * cos(a)
            if cz > 0.25 and 0.28 <= y <= 0.44:
                pz -= 0.016 * cz * exp(-((y - 0.37) / 0.07) ** 2)
            col = base_c
            if cz > 0.48 and abs(sx) < 0.32 and y > 0.08:
                col = OBSIDIAN if y < 0.41 else SKIN
            elif cz > 0.32 and 0.32 <= abs(sx) <= 0.48 and y > 0.06:
                col = GOLD if abs(abs(sx) - 0.36) < 0.045 else CRIMSON
            row.append((V((px, y, pz)), col))
        t_rows.append(row)
    f.patch("spine", "silk", t_rows, cap=False, flip=True)

    collar_rows = []
    for k in range(5):
        t = k / 4.0
        y = 0.47 + 0.145 * t
        rx = 0.112 + 0.032 * t
        rz = 0.095 + 0.025 * t
        row = []
        for i in range(28):
            a = tau * i / 28
            sx, cz = sin(a), -cos(a)
            py = y - 0.10 * t * (cz - 0.45) / 0.55 if cz > 0.45 else y
            c = GOLD if k == 4 else (CRIMSON if k == 3 else OBSIDIAN)
            row.append((V((rx * sx, py, -rz * cos(a) + 0.025 * t)), c))
        collar_rows.append(row)
    f.patch("spine", "silk", collar_rows, cap=False, flip=True)

    f.gem("spine", (0, 0.34, -0.144), (0.020, 0.038, 0.012), SKY)
    f.loop("spine", (0, 0.01, 0), 0.146, 0.016, GOLD, 24, V((1, 0, 0)), V((0, 0, 1)))

    add_flowing_coattails(f, joints, OBSIDIAN, SILK_DARK, CRIMSON, GOLD, SKY, 1.44, 1.26)
    if "scarf" in joints:
        for s in (-1, 1):
            ctrl = [(s * 0.07, 0.0, 0.09), (s * 0.19, -0.25, 0.24), (s * 0.30, -0.60, 0.36)]
            f.stroke("scarf", ctrl, 0.030, CRIMSON, GOLD, 10, 6, 0.15, slot="silk", taper=0.20)
    for idx_r in (0, 1):
        rb = "ribbon" + str(idx_r)
        if rb in joints:
            s = -1 if idx_r == 0 else 1
            f.stroke(rb, [(s * 0.02, 0, 0.08), (s * 0.12, -0.26, 0.20), (s * 0.20, -0.58, 0.30)],
                     0.024, GOLD, CRIMSON, 8, 6, 0.14, slot="silk", taper=0.18)

    for s in (-1, 1):
        suf = "_L" if s < 0 else "_R"
        arm_b, elb_b = "arm" + suf, "elbow" + suf
        f.oval(arm_b, (s * 0.012, 0.012, 0), (0.078, 0.068, 0.072), SILK_DARK, 18, 8, slot="steel")
        f.stroke(arm_b, [(-s * 0.02, 0.075, -0.02), (s * 0.065, 0.072, 0.0), (s * 0.11, -0.02, 0.02)],
                 0.036, GOLD, OBSIDIAN, 8, 6, 0.44, slot="steel")
        f.tube(arm_b, [(0, 0.01, 0), (0, -0.10, 0), (0, -0.22, 0), (0, -0.315, 0)],
               [0.060, 0.054, 0.048, 0.045], OBSIDIAN, 20, "silk", tip=SILK_DARK)
        f.tube(elb_b, [(0, 0.02, 0), (0, -0.10, 0), (0, -0.22, 0), (0, -0.32, 0)],
               [0.048, 0.046, 0.042, 0.044], SILK_DARK, 20, "steel", tip=GOLD)
        f.loop(elb_b, (0, -0.28, 0), 0.047, 0.007, GOLD, 20, V((1, 0, 0)), V((0, 0, 1)))

    add_standard_weapons_and_hands(f)

    for s in (-1, 1):
        suf = "_L" if s < 0 else "_R"
        th_b, kn_b, ft_b = "thigh" + suf, "knee" + suf, "foot" + suf
        f.tube(th_b, [(0, 0.05, 0), (0, -0.10, 0), (0, -0.28, 0), (0, -0.46, 0)],
               [0.086, 0.082, 0.070, 0.060], OBSIDIAN, 22, "silk", tip=SILK_DARK)
        f.loop(th_b, (0, -0.18, 0), 0.078, 0.007, GOLD, 20, V((1, 0, 0)), V((0, 0, 1)))
        f.tube(kn_b, [(0, 0.03, 0), (0, -0.12, 0), (0, -0.26, 0), (0, -0.401, 0)],
               [0.064, 0.064, 0.054, 0.048], SILK_DARK, 22, "steel", tip=GOLD)
        f.gem(kn_b, (0, 0.01, -0.070), (0.028, 0.068, 0.018), GOLD)
        boot_rows = []
        for y, rx, rz, z0, col in [(0.025, 0.050, 0.060, 0.0, GOLD), (-0.015, 0.054, 0.088, -0.024, OBSIDIAN),
                                   (-0.052, 0.056, 0.122, -0.048, SILK_DARK), (-0.074, 0.054, 0.126, -0.050, BRASS)]:
            row = []
            for i in range(22):
                a = tau * i / 22
                taper = 1.0 - 0.26 * max(0.0, -cos(a))
                row.append((V((rx * taper * sin(a), y, z0 - rz * cos(a))), col))
            boot_rows.append(row)
        f.patch(ft_b, "steel", boot_rows, flip=False)


# ==============================================================================
# MODEL 3: HeroValkyrie — Gleaming White-Gold Cyber-Valkyrie with Lush Twin-Tails
# ==============================================================================
def sculpt_valkyrie_seraph(groups, joints):
    groups["body"] = []
    groups["free_hand"] = []
    f = Form(groups, joints)
    atelier.portrait(f, False)

    f.joint("cascade", "pony", (0, -0.09, 0.16))
    f.joint("cascade_end", "cascade", (0, -0.16, 0.07))
    for s in (-1, 1):
        f.stroke("head", [(s * 0.078, 0.115, -0.045), (s * 0.145, 0.175, 0.015), (s * 0.215, 0.255, 0.085)],
                 0.024, GOLD, PLATINUM, 10, 6, 0.28, slot="steel", taper=0.06)
        f.stroke("head", [(s * 0.082, 0.085, -0.032), (s * 0.152, 0.125, 0.035), (s * 0.205, 0.165, 0.095)],
                 0.018, GOLD, SKY, 8, 6, 0.26, slot="steel", taper=0.05)
        b_lock = "lock" + str(int(s > 0))
        off = f.origin("head") - f.origin(b_lock)
        f.stroke(b_lock, [V((s * 0.095, 0.088, -0.068)) + off, V((s * 0.138, -0.04, -0.082)) + off, V((s * 0.115, -0.24, -0.055)) + off],
                 0.028, PLATINUM, GOLD, 10, 7, 0.36, slot="hair", taper=0.04)
        f.loop("pony", (s * 0.105, 0.065, 0.035), 0.032, 0.008, GOLD, 18)
        for k in range(3):
            ang_off = (k - 1) * 0.032
            ctrl = [
                (s * (0.105 + 0.012 * k), 0.065, 0.035),
                (s * (0.245 + 0.025 * k), 0.115 - 0.02 * k, 0.125 + ang_off),
                (s * (0.315 + 0.030 * k), -0.26 - 0.04 * k, 0.225 + ang_off),
                (s * (0.265 + 0.020 * k), -0.78 - 0.06 * k, 0.265 + ang_off),
            ]
            path, radii, weights = [], [], []
            for i in range(16):
                t = i / 15.0
                path.append(curve(ctrl, t))
                w = (0.058 - 0.008 * abs(k - 1)) * (0.55 + 0.55 * sin(pi * t)) * (1.0 - 0.88 * t ** 3.6)
                radii.append((w, w * 0.72))
                a_w = min(1.0, max(0.0, (t - 0.26) * 2.8))
                h_w = min(1.0, max(0.0, (t - 0.62) * 2.8))
                weights.append({"pony": 1.0 - a_w, "cascade": a_w - h_w, "cascade_end": h_w})
            f.tube("pony", path, radii, PLATINUM, 10, "hair", V((1, 0, 0)), HAIR_TIP, weights, 0.05)

    add_neck(f, 0.96, SKIN, PLATINUM, True)

    segs = 40
    torso_profile = [
        (-0.07, 0.142, 0.106,  0.000, AZURE),
        ( 0.01, 0.132, 0.098,  0.000, GOLD),
        ( 0.09, 0.104, 0.080,  0.004, PLATINUM),
        ( 0.18, 0.096, 0.075,  0.004, AZURE),
        ( 0.26, 0.116, 0.094,  0.000, PLATINUM),
        ( 0.34, 0.148, 0.126, -0.016, PLATINUM),
        ( 0.39, 0.158, 0.138, -0.024, PLATINUM),
        ( 0.44, 0.152, 0.116, -0.012, GOLD),
        ( 0.47, 0.150, 0.096, -0.002, PLATINUM),
    ]
    t_rows = []
    for y, rx, rz, z_off, base_c in torso_profile:
        row = []
        for i in range(segs):
            a = tau * i / segs
            sx, cz = sin(a), -cos(a)
            px = rx * sx
            pz = z_off - rz * cos(a)
            if cz > 0.10 and 0.26 <= y <= 0.46:
                bust_h = exp(-((y - 0.380) / 0.058) ** 2)
                bust_x = exp(-((abs(px) - 0.062) / 0.048) ** 2)
                valley = 0.015 * exp(-(px / 0.024) ** 2) * bust_h
                pz -= (0.046 * bust_h * bust_x - valley) * cz
            col = base_c
            if cz > 0.30 and abs(sx) < 0.22 and 0.22 < y < 0.43:
                col = SKY if abs(sx) < 0.08 else GOLD
            row.append((V((px, y, pz)), col))
        t_rows.append(row)
    f.patch("spine", "steel", t_rows, cap=False, flip=True)

    for s in (-1, 1):
        for k in range(2):
            f.stroke("spine", [
                (s * 0.125, 0.06 - 0.04 * k, -0.04 + 0.05 * k),
                (s * 0.245, -0.10 - 0.04 * k, 0.02 + 0.06 * k),
                (s * 0.295, -0.34 - 0.05 * k, 0.10 + 0.07 * k),
            ], 0.062 - 0.010 * k, PLATINUM, GOLD, 10, 6, 0.24, slot="steel", taper=0.14)
    f.gem("spine", (0, 0.35, -0.158), (0.020, 0.044, 0.012), SKY)

    add_flowing_coattails(f, joints, PLATINUM, AZURE, PLATINUM, GOLD, SKY, 1.38, 1.15)
    if "scarf" in joints:
        for s in (-1, 1):
            f.stroke("scarf", [(s * 0.06, 0.0, 0.08), (s * 0.22, -0.22, 0.22), (s * 0.36, -0.60, 0.36)],
                     0.036, PLATINUM, GOLD, 10, 6, 0.14, slot="silk", taper=0.18)
    for idx_r in (0, 1):
        rb = "ribbon" + str(idx_r)
        if rb in joints:
            s = -1 if idx_r == 0 else 1
            f.stroke(rb, [(s * 0.02, 0, 0.08), (s * 0.14, -0.24, 0.20), (s * 0.24, -0.56, 0.32)],
                     0.028, GOLD, SKY, 8, 6, 0.14, slot="silk", taper=0.16)

    for s in (-1, 1):
        suf = "_L" if s < 0 else "_R"
        arm_b, elb_b = "arm" + suf, "elbow" + suf
        f.oval(arm_b, (0, 0.008, 0), (0.058, 0.054, 0.056), PLATINUM, 18, 8, slot="steel")
        f.stroke(arm_b, [(0, 0.055, -0.01), (s * 0.095, 0.095, 0.02), (s * 0.165, 0.145, 0.055)],
                 0.032, PLATINUM, GOLD, 8, 6, 0.28, slot="steel", taper=0.10)
        f.tube(arm_b, [(0, 0.01, 0), (0, -0.10, 0), (0, -0.22, 0), (0, -0.315, 0)],
               [0.048, 0.043, 0.038, 0.035], AZURE, 20, "silk", tip=PLATINUM)
        f.tube(elb_b, [(0, 0.02, 0), (0, -0.11, 0), (0, -0.22, 0), (0, -0.32, 0)],
               [0.042, 0.040, 0.038, 0.042], PLATINUM, 20, "steel", tip=GOLD)
        f.gem(elb_b, (s * 0.040, -0.14, -0.012), (0.010, 0.048, 0.010), SKY)

    add_standard_weapons_and_hands(f)

    for s in (-1, 1):
        suf = "_L" if s < 0 else "_R"
        th_b, kn_b, ft_b = "thigh" + suf, "knee" + suf, "foot" + suf
        skin_th = []
        for y, rx, rz, col in [(0.05, 0.074, 0.078, AZURE), (-0.06, 0.077, 0.081, SKIN), (-0.18, 0.069, 0.072, SKIN)]:
            skin_th.append([(V((rx * sin(tau * i / 24), y, -rz * cos(tau * i / 24))), col) for i in range(24)])
        f.patch(th_b, "skin", skin_th, cap=False, flip=False)
        f.tube(th_b, [(0, -0.17, 0), (0, -0.28, 0), (0, -0.46, 0)], [0.070, 0.064, 0.052], PLATINUM, 22, "steel", tip=GOLD)
        f.tube(kn_b, [(0, 0.03, 0), (0, -0.12, 0), (0, -0.28, 0), (0, -0.401, 0)],
               [0.058, 0.059, 0.050, 0.042], PLATINUM, 22, "steel", tip=GOLD)
        f.gem(kn_b, (0, 0.01, -0.064), (0.022, 0.062, 0.014), GOLD)
        f.gem(kn_b, (0, 0.015, -0.072), (0.011, 0.034, 0.009), SKY)
        boot_rows = []
        for y, rx, rz, z0, col in [(0.025, 0.042, 0.052, 0.0, GOLD), (-0.015, 0.045, 0.075, -0.022, PLATINUM),
                                   (-0.052, 0.047, 0.108, -0.046, AZURE), (-0.074, 0.045, 0.112, -0.048, GOLD)]:
            row = []
            for i in range(22):
                a = tau * i / 22
                taper = 1.0 - 0.34 * max(0.0, -cos(a))
                row.append((V((rx * taper * sin(a), y, z0 - rz * cos(a))), col))
            boot_rows.append(row)
        f.patch(ft_b, "steel", boot_rows, flip=False)


# ==============================================================================
# MODEL 4: HeroShadow — Wolf-Cut Cyber-Shinobi Assassin with Oversized Scarf!
# ==============================================================================
def sculpt_shadow_assassin(groups, joints):
    groups["body"] = []
    groups["free_hand"] = []
    f = Form(groups, joints)
    atelier.portrait(f, False)

    f.joint("cascade", "pony", (0, -0.08, 0.15))
    f.joint("cascade_end", "cascade", (0, -0.12, 0.06))
    for s in (-1, 1):
        f.stroke("head", [(s * 0.072, 0.132, -0.015), (s * 0.125, 0.228, 0.015), (s * 0.145, 0.282, 0.035)],
                 0.026, OBSIDIAN, SKY, 8, 6, 0.45, slot="steel", taper=0.05)
        b_lock = "lock" + str(int(s > 0))
        off = f.origin("head") - f.origin(b_lock)
        f.stroke(b_lock, [V((s * 0.095, 0.085, -0.068)) + off, V((s * 0.132, -0.025, -0.078)) + off, V((s * 0.105, -0.165, -0.052)) + off],
                 0.028, HAIR_BASE, HAIR_TIP, 8, 6, 0.40, slot="hair", taper=0.04)
    for j in range(-4, 5):
        u = j / 4.0
        ctrl = [(0.04 * u, 0.05, 0.02), (0.14 * u, -0.01, 0.14), (0.18 * u, -0.16, 0.18), (0.16 * u, -0.34 + 0.05 * abs(u), 0.21)]
        f.stroke("pony", ctrl, 0.036 - 0.002 * abs(j), HAIR_BASE, HAIR_TIP, 9, 6, 0.42, slot="hair", taper=0.04)

    add_neck(f, 0.96, SKIN, OBSIDIAN, False)

    sc_rows = []
    for k in range(6):
        t = k / 5.0
        y = 0.455 + 0.14 * t
        rx = 0.148 - 0.024 * t + 0.012 * sin(t * pi * 2.0)
        rz = 0.126 - 0.018 * t
        row = []
        for i in range(30):
            a = tau * i / 30
            c = GOLD if k in (0, 5) else (CRIMSON if k % 2 == 1 else OBSIDIAN)
            row.append((V((rx * sin(a), y, -rz * cos(a) + 0.012)), c))
        sc_rows.append(row)
    f.patch("spine", "silk", sc_rows, cap=False, flip=True)
    if "scarf" in joints:
        for s in (-1, 1):
            ctrl = [(s * 0.05, 0.04, 0.09), (s * 0.18, -0.18, 0.26), (s * 0.32, -0.58, 0.44), (s * 0.40, -1.08, 0.56)]
            f.stroke("scarf", ctrl, 0.072, CRIMSON, GOLD, 14, 7, 0.16, slot="silk", taper=0.22)

    segs = 38
    torso_profile = [
        (-0.07, 0.140, 0.104,  0.000, OBSIDIAN),
        ( 0.02, 0.130, 0.096,  0.000, GOLD),
        ( 0.10, 0.102, 0.078,  0.004, OBSIDIAN),
        ( 0.18, 0.094, 0.073,  0.004, SKIN),
        ( 0.25, 0.112, 0.090,  0.000, OBSIDIAN),
        ( 0.34, 0.144, 0.122, -0.015, OBSIDIAN),
        ( 0.39, 0.154, 0.134, -0.022, SILK_DARK),
        ( 0.45, 0.146, 0.106, -0.008, CRIMSON),
    ]
    t_rows = []
    for y, rx, rz, z_off, base_c in torso_profile:
        row = []
        for i in range(segs):
            a = tau * i / segs
            sx, cz = sin(a), -cos(a)
            px = rx * sx
            pz = z_off - rz * cos(a)
            if cz > 0.10 and 0.26 <= y <= 0.45:
                bust_h = exp(-((y - 0.375) / 0.056) ** 2)
                bust_x = exp(-((abs(px) - 0.060) / 0.046) ** 2)
                pz -= (0.042 * bust_h * bust_x) * cz
            col = base_c
            if cz > 0.40 and abs(sx) < 0.20 and 0.25 <= y <= 0.44:
                col = GOLD if abs(sx) > 0.12 else SKY
            row.append((V((px, y, pz)), col))
        t_rows.append(row)
    f.patch("spine", "silk", t_rows, cap=False, flip=True)

    add_flowing_coattails(f, joints, OBSIDIAN, CRIMSON, OBSIDIAN, GOLD, SKY, 1.12, 0.92)
    for idx_r in (0, 1):
        rb = "ribbon" + str(idx_r)
        if rb in joints:
            s = -1 if idx_r == 0 else 1
            f.stroke(rb, [(s * 0.02, 0, 0.08), (s * 0.14, -0.25, 0.22), (s * 0.24, -0.62, 0.34)],
                     0.034, CRIMSON, SKY, 10, 6, 0.14, slot="silk", taper=0.15)

    for s in (-1, 1):
        suf = "_L" if s < 0 else "_R"
        arm_b, elb_b = "arm" + suf, "elbow" + suf
        f.oval(arm_b, (0, 0.005, 0), (0.054, 0.052, 0.052), OBSIDIAN, 16, 8, slot="silk")
        f.tube(arm_b, [(0, 0.01, 0), (0, -0.10, 0), (0, -0.21, 0), (0, -0.315, 0)],
               [0.048, 0.043, 0.038, 0.034], SKIN, 18, "skin", tip=SKIN_SHADE)
        f.tube(elb_b, [(0, 0.02, 0), (0, -0.10, 0), (0, -0.22, 0), (0, -0.32, 0)],
               [0.040, 0.039, 0.037, 0.040], OBSIDIAN, 18, "silk", tip=CRIMSON)
        f.gem(elb_b, (s * 0.042, -0.14, 0.010), (0.008, 0.095, 0.014), SKY)

    add_standard_weapons_and_hands(f)

    for s in (-1, 1):
        suf = "_L" if s < 0 else "_R"
        th_b, kn_b, ft_b = "thigh" + suf, "knee" + suf, "foot" + suf
        f.tube(th_b, [(0, 0.05, 0), (0, -0.12, 0), (0, -0.28, 0), (0, -0.46, 0)],
               [0.076, 0.075, 0.064, 0.052], OBSIDIAN, 20, "silk", tip=SILK_DARK)
        f.loop(th_b, (0, -0.15, 0), 0.076, 0.008, GOLD, 20, V((1, 0, 0)), V((0, 0, 1)))
        f.gem(th_b, (s * 0.076, -0.15, 0), (0.012, 0.046, 0.016), CRIMSON)
        f.tube(kn_b, [(0, 0.03, 0), (0, -0.12, 0), (0, -0.26, 0), (0, -0.401, 0)],
               [0.056, 0.058, 0.048, 0.042], OBSIDIAN, 20, "steel", tip=CRIMSON)
        f.gem(kn_b, (0, 0.01, -0.062), (0.016, 0.048, 0.012), SKY)
        boot_rows = []
        for y, rx, rz, z0, col in [(0.025, 0.042, 0.052, 0.0, GOLD), (-0.015, 0.045, 0.076, -0.022, OBSIDIAN),
                                   (-0.052, 0.047, 0.108, -0.046, CRIMSON), (-0.074, 0.045, 0.112, -0.048, OBSIDIAN)]:
            row = []
            for i in range(22):
                a = tau * i / 22
                taper = 1.0 - 0.34 * max(0.0, -cos(a))
                row.append((V((rx * taper * sin(a), y, z0 - rz * cos(a))), col))
            boot_rows.append(row)
        f.patch(ft_b, "steel", boot_rows, flip=False)


BUILDERS = [
    ("AnimeHeroine", sculpt_celestial_heroine),
    ("HeroRonin", sculpt_male_ronin),
    ("HeroValkyrie", sculpt_valkyrie_seraph),
    ("HeroShadow", sculpt_shadow_assassin),
]


def build_one(name, fn, raw_data, sb_body):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    data = json.loads(raw_data)
    groups, joints = data["groups"], data["rig"]
    fn(groups, joints)

    ns = {"__file__": str(ROOT / "star_blend.py"), "sys": sys}
    sys.argv_backup = list(sys.argv)
    sys.argv = ["blender", "--", str(OUT_DIR), "--craft"]
    exec(compile(sb_body, str(ROOT / "star_blend.py"), "exec"), ns)
    sys.argv = sys.argv_backup

    rig = ns["armature"](joints)
    materials = []
    for slot in ("steel", "silk", "hair", "face", "skin"):
        mat = bpy.data.materials.new(slot)
        mat.use_nodes = True
        mat.use_backface_culling = True
        nodes, links = mat.node_tree.nodes, mat.node_tree.links
        bsdf = nodes.get("Principled BSDF")
        p_node = nodes.new("ShaderNodeVertexColor")
        p_node.layer_name = "Paint"
        links.new(p_node.outputs["Color"], bsdf.inputs["Base Color"])
        atelier.finish("face" if slot == "skin" else slot, nodes, links, p_node, bsdf)
        if slot == "steel":
            bevel = nodes.new("ShaderNodeBevel")
            bevel.inputs["Radius"].default_value = 0.0015
            bevel.samples = 3
            links.new(bevel.outputs["Normal"], bsdf.inputs["Normal"])
        materials.append(mat)

    objects = [ns["surface"](group, parts, rig, materials) for group, parts in groups.items()]
    tri_counts = [(o.name, len(o.data.polygons)) for o in objects]
    print(f"ROSTER_BUILD {name} TRIS={tri_counts} TOTAL={sum(n for _, n in tri_counts)}", flush=True)
    atelier.check("Warden", objects)
    ns["unwrap"](objects)
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    ns["export_skin"](name)
    ns["bake"](name, materials, 1024)
    print(f"ROSTER_EXPORT_OK {name} -> {OUT_DIR / (name + '.glb')}", flush=True)


def main():
    raw_data = (WORK / "Warden.json").read_text(encoding="utf-8")
    sb_code = (ROOT / "star_blend.py").read_text(encoding="utf-8")
    sb_body = sb_code.split("\nfor character in ")[0]
    for name, fn in BUILDERS:
        if name in ONLY:
            build_one(name, fn, raw_data, sb_body)


if __name__ == "__main__":
    main()
