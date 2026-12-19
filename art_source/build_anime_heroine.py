"""Sculpt a brand-new high-polygon (~28k tri) AAA 3D Anime Swordswoman (AnimeHeroine.glb + .png)
in Blender 4.3.2, inspired by top 3D anime action games (Wuthering Waves / Honkai: Star Rail / PGR),
rigged cleanly to the exact StarWarden bind skeleton with dedicated anime skin, hair, silk, steel & face slots."""
import json
import math
import sys
from math import cos, sin, pi, tau, exp
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector as V

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))
import atelier
from atelier import Form, paint, mix, curve, GOLD, BRASS, IVORY, SKY, INK, ICE, MOON, NIGHT, WINE, COAL

ARGS = sys.argv[sys.argv.index("--") + 1:]
WORK = Path(ARGS[0])
OUT_DIR = Path(ARGS[1])

SKIN = "ffdcc7"
SKIN_SHADE = "f5bfa8"
SILK_DARK = "121b38"
SILK_MID = "223666"
WHITE_SILK = "f4f7ff"
PEARL_SHADOW = "d2dcf5"
HAIR_BASE = "e2ecff"
HAIR_TIP = "7dd9ff"
STOCKING = "171930"


def sculpt_anime_heroine(groups, joints):
    groups["body"] = []
    groups["free_hand"] = []
    f = Form(groups, joints)

    # 1. Expressive 48-ring V-Line Anime Face, Ears, Earrings & Layered Framing Bangs
    atelier.portrait(f, False)

    # Graceful sweeping curved anime ahoge + side framing temple-locks curving inward toward cheeks
    f.stroke("head", [(0.005, 0.162, -0.015), (0.048, 0.238, -0.068), (-0.015, 0.265, -0.105), (-0.055, 0.228, -0.125)],
             0.014, HAIR_BASE, SKY, 10, 6, 0.42, slot="hair", taper=0.04)
    for s in (-1, 1):
        b_lock = "lock" + str(int(s > 0))
        off = f.origin("head") - f.origin(b_lock)
        # Lush sculpted hime-cut cheek locks curving naturally over collarbone
        for k in range(2):
            ctrl = [
                V((s * (0.098 + 0.016 * k), 0.088 - 0.008 * k, -0.068 + 0.015 * k)) + off,
                V((s * (0.142 + 0.015 * k), -0.035 - 0.015 * k, -0.088 + 0.018 * k)) + off,
                V((s * (0.122 + 0.012 * k), -0.19 - 0.03 * k, -0.075 + 0.015 * k)) + off,
                V((s * (0.105 + 0.020 * k), -0.34 - 0.04 * k, -0.042 + 0.018 * k)) + off,
            ]
            f.stroke(b_lock, ctrl, 0.032 - 0.006 * k, HAIR_BASE, HAIR_TIP, 12, 8, 0.36, slot="hair", taper=0.05)

    # Lush Solid-Volume Layered Back Hair Cascade (smooth overlapping curved anime hair mantle — zero spaghetti gaps!)
    f.joint("cascade", "pony", (0, -0.094, 0.194))
    f.joint("cascade_end", "cascade", (0, -0.168, 0.065))
    # 1a. Continuous silky curved inner hair sheet (multi-bone weighted pony -> cascade -> cascade_end)
    hair_rows = []
    h_cols = 28
    h_rings = 16
    for i in range(h_rings):
        t = i / float(h_rings - 1)
        # Sway gently downward and slightly outward in a graceful anime U-silhouette
        yc = 0.06 - 0.86 * t
        zc = 0.04 + 0.24 * sin(t * pi * 0.62) + 0.06 * t
        half_w = (0.135 + 0.135 * sin(t * pi * 0.72)) * (1.0 - 0.28 * (t ** 3.2))
        a_w = min(1.0, max(0.0, (t - 0.24) * 3.0))
        h_w = min(1.0, max(0.0, (t - 0.60) * 3.0))
        wt = {"pony": 1.0 - a_w, "cascade": a_w - h_w, "cascade_end": h_w}
        tint_c = mix(paint(HAIR_BASE), paint(HAIR_TIP), t ** 1.3)
        row = []
        for sign in (1, -1):
            for c_i in range(h_cols):
                u = (c_i / float(h_cols - 1) * 2.0 - 1.0) * sign
                # Sculpted wavy locks along the hem + dramatic feathered V-cut anime hair tips!
                lock_wave = 0.018 * cos(u * 15.0) * (0.3 + 0.7 * t)
                tip_dip = -0.11 * (t ** 1.9) * (1.0 - 0.65 * u * u) - 0.075 * (t ** 2.2) * abs(sin(u * 9.5))
                px = u * half_w
                py = yc + tip_dip
                pz = zc - 0.055 * (1.0 - u * u) + lock_wave + sign * (0.015 * (1.0 - 0.70 * t))
                row.append((V((px, py, pz)), tint_c, (u * 0.45, t - 0.5), wt))
        hair_rows.append(row)
    f.patch("pony", "hair", hair_rows, wrap=True, cap=False, flip=False)

    # 1b. 7 sculpted outer glossy accent locks laying smoothly over the hair sheet for rich anime silhouette
    for j in range(-3, 4):
        u = j / 3.0
        ctrl = [
            (0.04 * u, 0.055, 0.03),
            (0.14 * u, 0.06 - 0.03 * abs(u), 0.17),
            (0.21 * u, -0.32, 0.27),
            (0.24 * u, -0.78 + 0.08 * abs(u), 0.29),
        ]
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

    # Starlight Ribbon & Gold Hair-Clasp Crown
    f.loop("pony", (0, 0.052, 0.045), 0.052, 0.007, GOLD, 24)
    for s in (-1, 1):
        f.stroke("pony", [(0, 0.052, 0.048), (s * 0.095, 0.11, 0.072), (s * 0.155, 0.065, 0.092)],
                 0.022, GOLD, SKY, 8, 6, 0.34, slot="steel")

    # 2. Seamless Lithe Feminine 3D Anime Torso (No dark AO seam — continuous neck/collarbone -> sculpted bust -> hourglass waist!)
    segs = 40
    # 2a. Bare upper chest / collarbone / graceful neck (open bottom tucked cleanly INSIDE bodice, cap=False!)
    neck_profile = [
        (0.41, 0.132, 0.096, -0.004, SKIN),
        (0.46, 0.148, 0.092,  0.000, SKIN),
        (0.51, 0.136, 0.078,  0.003, SKIN),
        (0.545, 0.058, 0.055, 0.002, SKIN),
        (0.61, 0.049, 0.048,  0.000, SKIN),
        (0.71, 0.046, 0.045, -0.004, SKIN),
    ]
    n_rows = []
    for y, rx, rz, z_off, col in neck_profile:
        row = []
        for i in range(segs):
            a = tau * i / segs
            row.append((V((rx * sin(a), y, z_off - rz * cos(a))), col))
        n_rows.append(row)
    f.patch("spine", "skin", n_rows, cap=False, flip=True)

    # Sleek Velvet Neck Choker with Cyan Star Gem
    ch_rows = []
    for y, r, c in [(0.558, 0.056, GOLD), (0.574, 0.057, SILK_DARK), (0.592, 0.055, GOLD)]:
        row = []
        for i in range(28):
            a = tau * i / 28
            row.append((V((r * sin(a), y, 0.002 - r * cos(a))), c))
        ch_rows.append(row)
    f.patch("spine", "silk", ch_rows, cap=False, flip=True)
    f.gem("spine", (0, 0.574, -0.059), (0.013, 0.023, 0.008), SKY)

    # 2b. Tailored Pearl-White & Midnight-Navy Feminine Anime Corset Bodice (unmistakable hourglass + sculpted bust!)
    torso_profile = [
        (-0.07, 0.144, 0.108,  0.000, SILK_DARK),
        ( 0.00, 0.138, 0.104,  0.000, SILK_DARK),
        ( 0.055, 0.120, 0.092, 0.002, GOLD),       # Sculpted golden waist sash
        ( 0.115, 0.103, 0.080, 0.004, SILK_DARK),  # Cinched corset lower
        ( 0.185, 0.095, 0.074, 0.005, SILK_MID),   # Slender anime hourglass waist
        ( 0.255, 0.114, 0.090, 0.000, WHITE_SILK), # Under-bust corset seam
        ( 0.315, 0.142, 0.118, -0.015, WHITE_SILK),# Lower bust curve
        ( 0.372, 0.156, 0.138, -0.025, WHITE_SILK),# Full sculpted anime bust apex
        ( 0.422, 0.150, 0.118, -0.014, WHITE_SILK),# Upper bust sweetheart curve
        ( 0.456, 0.154, 0.098, -0.002, GOLD),      # Sweetheart gold neckline trim
    ]
    t_rows = []
    for y, rx, rz, z_off, base_c in torso_profile:
        row = []
        for i in range(segs):
            a = tau * i / segs
            sx, cz = sin(a), -cos(a) # cz > 0 is front (-Z)
            px = rx * sx
            pz = z_off - rz * cos(a)
            if cz > 0.10 and 0.26 <= y <= 0.455:
                bust_h = exp(-((y - 0.370) / 0.058) ** 2)
                bust_x = exp(-((abs(px) - 0.062) / 0.048) ** 2)
                valley = 0.016 * exp(-(px / 0.024) ** 2) * bust_h
                pz -= (0.046 * bust_h * bust_x - valley) * cz
            col = base_c
            # Crisp high-contrast anime outfit patterning: white-silver front bodice, dark-navy corset waist & back
            if 0.24 <= y <= 0.455:
                if cz < 0.12:
                    col = SILK_DARK if abs(sx) < 0.80 else GOLD
                elif abs(sx) > 0.72:
                    col = SILK_MID
            if 0.11 <= y <= 0.245 and cz > 0.55 and abs(px) < 0.048:
                col = WHITE_SILK  # Central pearl corset front panel!
            row.append((V((px, y, pz)), col))
        t_rows.append(row)
    f.patch("spine", "silk", t_rows, cap=False, flip=True)

    # 2c. Tailored High-Fashion Cropped Off-Shoulder Anime Bolero Capelet (descending y -> flip=False!)
    cape_rows = []
    for k in range(7):
        t = k / 6.0
        y = 0.525 - 0.165 * t
        rx = 0.125 + 0.125 * (t ** 0.72)
        rz = 0.088 + 0.068 * t
        row = []
        for i in range(segs):
            a = tau * i / segs
            sx, cz = sin(a), -cos(a)
            front_cut = max(0.0, cz - 0.30)
            py = y + 0.095 * front_cut * (1.0 - 0.35 * t)
            px = rx * sx
            pz = -rz * cos(a) + 0.022 * t
            c = GOLD if k == 6 else (SKY if k == 5 and i % 4 == 0 else (WHITE_SILK if k <= 2 else SILK_MID))
            if cz > 0.35 and abs(sx) < 0.52:
                pz += 0.045 * front_cut
                c = WHITE_SILK if k < 5 else GOLD
            row.append((V((px, py, pz)), c))
        cape_rows.append(row)
    f.patch("spine", "silk", cape_rows, cap=False, flip=False)

    # Golden Bust Brooch & Diagonal Waist Sword-Sash Trim
    f.loop("spine", (0, 0.315, -0.154), 0.034, 0.004, GOLD, 20)
    f.gem("spine", (0, 0.315, -0.162), (0.016, 0.030, 0.010), SKY)
    for s in (-1, 1):
        f.stroke("spine", [(s * 0.045, 0.49, -0.095), (s * 0.145, 0.45, -0.115), (s * 0.225, 0.44, -0.02)],
                 0.014, GOLD, BRASS, 10, 6, 0.42, slot="steel")

    # 2d. Crisp Layered Anime Pleated Battle Miniskirt (open top tucked cleanly over hips — zero dark waist gap!)
    skirt_rows = []
    s_segs = 60
    for k in range(10):
        t = k / 9.0
        y = 0.072 - 0.305 * t
        rx = 0.118 + 0.165 * (t ** 1.12)
        rz = 0.094 + 0.155 * (t ** 1.12)
        row = []
        for i in range(s_segs):
            a = tau * i / s_segs
            pleat = 1.0 + (0.068 * t) * cos(16 * a)
            cz = -cos(a)
            # Subtle high-fashion front arch showing zettai-ryouiki thighs while draping lower at sides/back!
            hem_arch = 0.042 * max(0.0, cz) * (t ** 1.6)
            px = rx * pleat * sin(a)
            pz = -rz * pleat * cos(a) + 0.018 * t
            c = GOLD if k == 9 else (WHITE_SILK if k == 8 else (SILK_DARK if (i // 2) % 2 == 0 else SILK_MID))
            if k == 7 and (i % 4 == 0):
                c = SKY
            row.append((V((px, y + hem_arch, pz)), c))
        skirt_rows.append(row)
    f.patch("spine", "silk", skirt_rows, cap=False, flip=False)

    # 3. Flowing Rear Coat-Tails (hem0..4) starting cleanly BEHIND waist sash (zero front-hip clipping!)
    for idx_h in range(-2, 3):
        hb = "hem" + str(idx_h + 2)
        h_path = [
            (idx_h * 0.048, -0.42, -0.05 + 0.018 * abs(idx_h)),
            (idx_h * 0.095, -0.70,  0.06 + 0.022 * abs(idx_h)),
            (idx_h * 0.135, -0.94,  0.18 + 0.025 * abs(idx_h)),
            (idx_h * 0.165, -1.24 + 0.09 * abs(idx_h), 0.25 + 0.03 * abs(idx_h)),
        ]
        h_rows = []
        for j in range(13):
            t = j / 12.0
            ctr = curve(h_path, t)
            hw = 0.052 + 0.036 * sin(t * pi * 0.85) - 0.056 * (t ** 5.5)
            row = []
            for sign in (1, -1):
                for k in range(-5, 6):
                    u = -sign * k / 5.0
                    fold = (0.007 + 0.009 * t) * sin(5.6 * u + 2.0 * t + idx_h) + 0.011 * u * u
                    pt = ctr + V((u * hw, 0.05 * (t ** 4) * abs(u), fold + sign * 0.004))
                    c = (SILK_DARK if k % 3 else SILK_MID) if sign > 0 else WHITE_SILK
                    if abs(k) == 5 or j == 12:
                        c = GOLD
                    elif abs(k) == 4 or j == 11:
                        c = SKY if (j == 11 and abs(k) <= 2) else BRASS
                    row.append((pt, c))
            h_rows.append(row)
        f.patch(hb, "silk", h_rows)
        f.gem(hb, h_rows[9][5][0] + V((0, 0, 0.016)), (0.013, 0.055, 0.008), GOLD)
        f.gem(hb, h_rows[9][5][0] + V((0, 0, 0.022)), (0.007, 0.038, 0.005), SKY)
    if "scarf" in joints:
        for s in (-1, 1):
            ctrl = [(s * 0.06, 0.0, 0.09), (s * 0.18, -0.22, 0.23), (s * 0.28, -0.56, 0.35), (s * 0.34, -0.92, 0.43)]
            f.stroke("scarf", ctrl, 0.038, WHITE_SILK, SKY, 12, 6, 0.14, slot="silk", taper=0.22)
    for idx_r in (0, 1):
        rb = "ribbon" + str(idx_r)
        if rb in joints:
            s = -1 if idx_r == 0 else 1
            ctrl = [(s * 0.02, 0, 0.08), (s * 0.11, -0.22, 0.20), (s * 0.18, -0.48, 0.30), (s * 0.24, -0.76, 0.38)]
            f.stroke(rb, ctrl, 0.028, SILK_MID, SKY, 10, 6, 0.14, slot="silk", taper=0.18)

    # 4. Connected Anime Shoulders, Graceful Bare Upper Arms & Dramatic Detached Flared Bell-Sleeves!
    for s in (-1, 1):
        suf = "_L" if s < 0 else "_R"
        arm_b = "arm" + suf
        elb_b = "elbow" + suf
        # Rounded anime deltoid cap + smooth bare upper arm ("skin" slot)
        f.oval(arm_b, (0, 0.005, 0), (0.056, 0.054, 0.054), SKIN, 18, 8, slot="skin")
        u_path = [(0, 0.015, 0), (0, -0.06, 0), (0, -0.16, 0), (0, -0.26, 0), (0, -0.315, 0)]
        u_rad = [0.050, 0.045, 0.040, 0.036, 0.034]
        f.tube(arm_b, u_path, u_rad, SKIN, 20, "skin", tip=SKIN_SHADE)
        # Sleek metallic-gold winged shoulder-pauldron cuff + upper-arm starlight band
        f.loop(arm_b, (0, -0.15, 0), 0.042, 0.0045, GOLD, 20, V((1, 0, 0)), V((0, 0, 1)))
        f.stroke(arm_b, [(-s * 0.035, 0.045, -0.02), (s * 0.045, 0.058, 0.0), (s * 0.075, -0.02, 0.035)],
                 0.028, WHITE_SILK, GOLD, 8, 6, 0.36, slot="silk")
        f.gem(arm_b, (s * 0.055, 0.015, -0.012), (0.010, 0.024, 0.008), SKY)

        # Detached flared bell-sleeve on forearm with white lining, midnight silk outer & glowing cyan star trim
        sl_rows = []
        for k in range(10):
            t = k / 9.0
            y = 0.025 - 0.335 * t
            flare = 0.038 + 0.052 * (t ** 1.55)
            asym_z = 0.038 * (t ** 1.9)
            row = []
            for i in range(24):
                a = tau * i / 24
                fold = 1.0 + 0.06 * t * cos(6 * a)
                px = flare * fold * sin(a)
                pz = -flare * fold * cos(a) + asym_z * (0.5 + 0.5 * cos(a))
                c = GOLD if k == 9 else (SKY if k == 8 and i % 3 == 0 else (WHITE_SILK if -cos(a) > 0.15 else SILK_DARK))
                row.append((V((px, y, pz)), c))
            sl_rows.append(row)
        f.patch(elb_b, "silk", sl_rows, cap=False, flip=False)

    atelier.glove(f, "grip_R", 1)
    for k in ("single", "twin_left", "twin_right"):
        atelier.blade(f, k)
    f.group = "twin_left"
    atelier.glove(f, "grip_L", -1)
    f.group = "free_hand"
    atelier.glove(f, "hand_L", -1, True)
    f.group = "body"

    # 5. Long Slender Anime Legs, Zettai-Ryouiki Thigh-High Stockings & Armored Heeled Battle Boots!
    for s in (-1, 1):
        suf = "_L" if s < 0 else "_R"
        th_b = "thigh" + suf
        kn_b = "knee" + suf
        ft_b = "foot" + suf
        # Bare upper thigh on "skin" slot (open bottom cap=False so zero dark seam at stocking edge!)
        skin_th_rows = []
        for y, rx, rz, col in [(0.05, 0.075, 0.079, SKIN), (-0.04, 0.079, 0.083, SKIN),
                               (-0.13, 0.073, 0.076, SKIN), (-0.23, 0.067, 0.070, SKIN_SHADE)]:
            row = []
            for i in range(24):
                a = tau * i / 24
                row.append((V((rx * sin(a), y, -rz * cos(a))), col))
            skin_th_rows.append(row)
        f.patch(th_b, "skin", skin_th_rows, cap=False, flip=False)

        # Gold thigh garter + sleek midnight velvet thigh-high stocking
        stock_rows = []
        for y, rx, rz, col in [(-0.215, 0.070, 0.073, GOLD), (-0.238, 0.069, 0.072, GOLD),
                               (-0.260, 0.066, 0.069, STOCKING), (-0.355, 0.058, 0.060, STOCKING),
                               (-0.46, 0.051, 0.053, STOCKING)]:
            row = []
            for i in range(24):
                a = tau * i / 24
                row.append((V((rx * sin(a), y, -rz * cos(a))), col))
            stock_rows.append(row)
        f.patch(th_b, "silk", stock_rows, cap=False, flip=False)
        f.gem(th_b, (s * 0.067, -0.226, -0.015), (0.008, 0.024, 0.010), SKY)

        # Calf / Knee-high armored anime boot shaft
        ca_steps = [
            ( 0.03, 0.056, 0.059, GOLD),
            (-0.02, 0.055, 0.058, WHITE_SILK),
            (-0.10, 0.059, 0.063, SILK_DARK),
            (-0.20, 0.054, 0.057, SILK_DARK),
            (-0.31, 0.044, 0.047, SILK_MID),
            (-0.401, 0.041, 0.045, GOLD),
        ]
        ca_rows = []
        for y, rx, rz, col in ca_steps:
            row = []
            for i in range(24):
                a = tau * i / 24
                cz = -cos(a)
                c = WHITE_SILK if (cz > 0.50 and -0.32 < y < -0.01) else col
                row.append((V((rx * sin(a), y, -rz * cos(a))), c))
            ca_rows.append(row)
        f.patch(kn_b, "steel", ca_rows, cap=False, flip=False)
        f.gem(kn_b, (0, 0.01, -0.065), (0.022, 0.058, 0.014), GOLD)
        f.gem(kn_b, (0, 0.015, -0.073), (0.011, 0.034, 0.009), SKY)

        # Pointed Anime Heeled Boot Foot (lowest sole at y=-0.074 -> world y = 0.004 m)
        boot_rows = []
        b_profiles = [
            ( 0.025, 0.042, 0.052,  0.000, GOLD),
            (-0.015, 0.045, 0.075, -0.022, SILK_DARK),
            (-0.052, 0.048, 0.108, -0.046, WHITE_SILK),
            (-0.074, 0.046, 0.112, -0.048, BRASS),
        ]
        for y, rx, rz, z0, col in b_profiles:
            row = []
            for i in range(22):
                a = tau * i / 22
                cz = -cos(a)
                taper_x = 1.0 - 0.34 * max(0.0, cz)
                px = rx * taper_x * sin(a)
                pz = z0 - rz * cos(a)
                row.append((V((px, y, pz)), col))
            boot_rows.append(row)
        f.patch(ft_b, "steel", boot_rows, flip=False)


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    data = json.loads((WORK / "Warden.json").read_text(encoding="utf-8"))
    groups, joints = data["groups"], data["rig"]
    sculpt_anime_heroine(groups, joints)

    sb_code = (ROOT / "star_blend.py").read_text(encoding="utf-8")
    sb_body = sb_code.split("\nfor character in ")[0]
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
    print("ANIME_HEROINE_V2_TRIS", tri_counts, "TOTAL=", sum(n for _, n in tri_counts), flush=True)
    atelier.check("Warden", objects)
    ns["unwrap"](objects)
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    ns["export_skin"]("AnimeHeroine")
    ns["bake"]("AnimeHeroine", materials, 1024)
    print("ANIME_HEROINE_V2_EXPORT_OK", OUT_DIR / "AnimeHeroine.glb", flush=True)


if __name__ == "__main__":
    main()
