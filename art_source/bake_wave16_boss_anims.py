"""
Wave-16A — Bespoke Blender 4.3.2 Keyframe NLA Animation Baker for 6 Non-Humanoid Bosses
Bakes 6 smooth BEZIER-eased NLA strips directly into each sculpted PBR boss GLB:
  - sky_wyvern.glb (15 bones)
  - arachnid.glb   (29 bones, 8x3-joint articulated legs)
  - eldritch.glb   (30 bones, 3 Ophanim rings + 8x3-joint tentacles)
  - dragon.glb     (15 bones)
  - storm.glb      (15 bones)
  - empress.glb    (13 bones, 6 floating mirror-prism wings)

Clips baked into every boss (30 FPS, seamless loop on idle & move):
  1. idle         : Natural breathing, weight shift, organic wing/leg/tentacle rhythm
  2. move         : Flight glide / tetrapod spider crawl / regal levitation
  3. wind_attack  : Coiled anticipation telegraph (wings drawn, spider rears, rings contract)
  4. strike       : Explosive forward lunge & secondary tail/wing/tentacle follow-through
  5. stagger      : Posture break violent recoil & heavy slump
  6. defeat       : Dramatic floor collapse (wings fold, legs curl, rings skew & drop)

100% original procedural keyframe animation (CC0 / Project Original).
"""
import bpy
import hashlib
import math
import os
from mathutils import Quaternion, Vector

BOSSES_DIR = r"d:\GITHUB\EclipseAscension\custom_assets\bosses"


def set_char_rot(pb, rx_deg, ry_deg, rz_deg):
    """Apply character-space Euler rotation (X=pitch, Z=yaw, -Y=roll) in bone local space."""
    q_char = (
        Quaternion(Vector((0.0, 0.0, 1.0)), math.radians(ry_deg))
        @ Quaternion(Vector((1.0, 0.0, 0.0)), math.radians(rx_deg))
        @ Quaternion(Vector((0.0, -1.0, 0.0)), math.radians(rz_deg))
    )
    rest_q = pb.bone.matrix_local.to_3x3().to_quaternion().normalized()
    q_local = (rest_q.inverted() @ q_char @ rest_q).normalized()
    pb.rotation_mode = "QUATERNION"
    pb.rotation_quaternion = q_local


def set_char_loc(pb, dx, dy, dz):
    """Apply character-space translation offset in bone local space."""
    rest_q = pb.bone.matrix_local.to_3x3().to_quaternion().normalized()
    pb.location = rest_q.inverted() @ Vector((dx, dy, dz))


def clamp_boss_emissions(boss_key):
    """Ensure baked emissive materials stay within Wave-14C/16 HDR bloom budget."""
    for mat in bpy.data.materials:
        if not mat.use_nodes or not mat.node_tree:
            continue
        mn = mat.name.lower()
        for n in mat.node_tree.nodes:
            if n.type == "BSDF_PRINCIPLED" and "Emission Strength" in n.inputs:
                cur = float(n.inputs["Emission Strength"].default_value)
                if boss_key == "empress" and "gown" in mn:
                    n.inputs["Emission Strength"].default_value = min(cur, 0.16)
                elif boss_key == "empress" and ("prism" in mn or "glow" in mn):
                    n.inputs["Emission Strength"].default_value = min(cur, 1.45)
                elif cur > 2.35:
                    n.inputs["Emission Strength"].default_value = 2.35


def dragon_clips(has_neck2=True, has_tail3=True):
    """Organic wing-phase-lagged dragon clips for sky_wyvern, dragon & storm."""
    def pose_d(
        body=(0, 0, 0), body_loc=(0, 0, 0),
        wl0=(0, 0, 0), wl1=(0, 0, 0), wr0=None, wr1=None,
        n0=(0, 0, 0), n1=(0, 0, 0), n2=(0, 0, 0), head=(0, 0, 0), jaw=0.0,
        t0=(0, 0, 0), t1=(0, 0, 0), t2=(0, 0, 0), t3=(0, 0, 0),
        ll=(0, 0, 0), lr=None
    ):
        if wr0 is None:
            wr0 = (wl0[0], -wl0[1], -wl0[2])
        if wr1 is None:
            wr1 = (wl1[0], -wl1[1], -wl1[2])
        if lr is None:
            lr = (ll[0], -ll[1], -ll[2])
        d = {
            "body": (body, body_loc),
            "wing_l_0": (wl0, None), "wing_l_1": (wl1, None),
            "wing_r_0": (wr0, None), "wing_r_1": (wr1, None),
            "neck_0": (n0, None), "neck_1": (n1, None),
            "head": (head, None), "jaw": ((jaw, 0, 0), None),
            "tail_0": (t0, None), "tail_1": (t1, None), "tail_2": (t2, None),
            "leg_l": (ll, None), "leg_r": (lr, None),
        }
        if has_neck2:
            d["neck_2"] = (n2, None)
        if has_tail3:
            d["tail_3"] = (t3, None)
        return d

    return {
        # 1. IDLE (48 frames = 1.6s seamless breathing & steady hover/wings)
        "idle": [
            (0, pose_d(body=(3, 0, 0), body_loc=(0, 0, 0.08), wl0=(8, -10, -24), wl1=(4, 0, -18),
                       n0=(4, -3, 0), n1=(-3, 3, 0), n2=(2, 2, 0), head=(-4, 0, 0), jaw=-8,
                       t0=(4, -8, 0), t1=(2, -12, 0), t2=(-2, 8, 0), t3=(-4, 14, 0))),
            (12, pose_d(body=(6, 0, 0), body_loc=(0, 0, -0.10), wl0=(14, -4, 18), wl1=(8, 0, -10),
                        n0=(7, 3, 0), n1=(2, -3, 0), n2=(-2, -3, 0), head=(-6, 2, 0), jaw=-12,
                        t0=(2, 6, 0), t1=(-2, 10, 0), t2=(3, -6, 0), t3=(4, -12, 0))),
            (24, pose_d(body=(-2, 0, 0), body_loc=(0, 0, 0.16), wl0=(6, -14, 28), wl1=(10, 0, 22),
                        n0=(-2, 5, 0), n1=(-4, 4, 0), n2=(-4, 2, 0), head=(2, -2, 0), jaw=-6,
                        t0=(-3, 10, 0), t1=(-4, 14, 0), t2=(2, -10, 0), t3=(5, -15, 0))),
            (36, pose_d(body=(1, 0, 0), body_loc=(0, 0, 0.22), wl0=(4, -16, -14), wl1=(2, 0, 12),
                        n0=(2, -4, 0), n1=(-2, -2, 0), n2=(3, 0, 0), head=(-2, 0, 0), jaw=-10,
                        t0=(3, -6, 0), t1=(4, -10, 0), t2=(-3, 6, 0), t3=(-3, 10, 0))),
            (48, pose_d(body=(3, 0, 0), body_loc=(0, 0, 0.08), wl0=(8, -10, -24), wl1=(4, 0, -18),
                        n0=(4, -3, 0), n1=(-3, 3, 0), n2=(2, 2, 0), head=(-4, 0, 0), jaw=-8,
                        t0=(4, -8, 0), t1=(2, -12, 0), t2=(-2, 8, 0), t3=(-4, 14, 0))),
        ],
        # 2. MOVE (32 frames = 1.06s powerful forward wingbeat & stride)
        "move": [
            (0, pose_d(body=(-8, 0, 0), body_loc=(0, 0, 0.22), wl0=(10, -16, -38), wl1=(6, 0, -26),
                       n0=(-6, 0, 0), n1=(-4, 0, 0), n2=(-2, 0, 0), head=(8, 0, 0), jaw=-10,
                       t0=(-4, -12, 0), t1=(-2, -16, 0), t2=(2, 10, 0), t3=(4, 16, 0), ll=(18, 0, 0), lr=(-16, 0, 0))),
            (8, pose_d(body=(-2, 0, 0), body_loc=(0, 0, -0.14), wl0=(18, -2, 32), wl1=(12, 0, -12),
                       n0=(-2, 4, 0), n1=(2, 4, 0), n2=(3, 0, 0), head=(2, 0, 0), jaw=-16,
                       t0=(2, 8, 0), t1=(4, 14, 0), t2=(-2, -8, 0), t3=(-4, -14, 0), ll=(-16, 0, 0), lr=(18, 0, 0))),
            (16, pose_d(body=(-10, 0, 0), body_loc=(0, 0, 0.30), wl0=(6, -20, 42), wl1=(14, 0, 34),
                        n0=(-8, -4, 0), n1=(-5, -3, 0), n2=(-3, 0, 0), head=(10, 0, 0), jaw=-8,
                        t0=(-5, 14, 0), t1=(-3, 18, 0), t2=(3, -12, 0), t3=(5, -18, 0), ll=(16, 0, 0), lr=(-14, 0, 0))),
            (24, pose_d(body=(-5, 0, 0), body_loc=(0, 0, 0.36), wl0=(8, -22, -12), wl1=(4, 0, 18),
                        n0=(-4, 2, 0), n1=(-2, 2, 0), n2=(0, 0, 0), head=(5, 0, 0), jaw=-12,
                        t0=(0, -8, 0), t1=(2, -12, 0), t2=(-2, 8, 0), t3=(-2, 12, 0), ll=(-14, 0, 0), lr=(16, 0, 0))),
            (32, pose_d(body=(-8, 0, 0), body_loc=(0, 0, 0.22), wl0=(10, -16, -38), wl1=(6, 0, -26),
                        n0=(-6, 0, 0), n1=(-4, 0, 0), n2=(-2, 0, 0), head=(8, 0, 0), jaw=-10,
                        t0=(-4, -12, 0), t1=(-2, -16, 0), t2=(2, 10, 0), t3=(4, 16, 0), ll=(18, 0, 0), lr=(-16, 0, 0))),
        ],
        # 3. WIND_ATTACK (30 frames = 1.0s dramatic coil rear-up & roaring jaw open)
        "wind_attack": [
            (0, pose_d(body=(4, 0, 0), body_loc=(0, 0, 0.05), wl0=(8, -10, -16), wl1=(4, 0, -12),
                       n0=(4, 0, 0), n1=(2, 0, 0), n2=(0, 0, 0), head=(-4, 0, 0), jaw=-12,
                       t0=(4, 0, 0), t1=(6, 0, 0), t2=(4, 0, 0), t3=(2, 0, 0))),
            (18, pose_d(body=(24, 0, 0), body_loc=(0, -0.35, 0.62), wl0=(-16, -32, -46), wl1=(-8, -14, -36),
                        n0=(18, 0, 0), n1=(16, 0, 0), n2=(12, 0, 0), head=(-18, 0, 0), jaw=-46,
                        t0=(-16, -10, 0), t1=(-14, -14, 0), t2=(-10, 8, 0), t3=(-8, 12, 0), ll=(-26, 0, 0))),
            (30, pose_d(body=(28, 0, 0), body_loc=(0, -0.42, 0.72), wl0=(-20, -36, -52), wl1=(-10, -16, -42),
                        n0=(22, 0, 0), n1=(18, 0, 0), n2=(14, 0, 0), head=(-22, 0, 0), jaw=-54,
                        t0=(-18, 8, 0), t1=(-16, 12, 0), t2=(-12, -8, 0), t3=(-10, -12, 0), ll=(-30, 0, 0))),
        ],
        # 4. STRIKE (22 frames = 0.73s explosive lunge forward, wings slam out, tail whips!)
        "strike": [
            (0, pose_d(body=(22, 0, 0), body_loc=(0, -0.30, 0.55), wl0=(-14, -30, -44), wl1=(-8, -12, -32),
                       n0=(16, 0, 0), n1=(14, 0, 0), n2=(10, 0, 0), head=(-14, 0, 0), jaw=-52,
                       t0=(-14, 0, 0), t1=(-10, 0, 0), t2=(-8, 0, 0), t3=(-6, 0, 0))),
            (7, pose_d(body=(-26, 0, 0), body_loc=(0, 0.65, -0.32), wl0=(24, 18, 44), wl1=(18, 12, 34),
                       n0=(-20, 0, 0), n1=(-16, 0, 0), n2=(-12, 0, 0), head=(14, 0, 0), jaw=-42,
                       t0=(18, 22, 0), t1=(16, 28, 0), t2=(12, 24, 0), t3=(8, 20, 0), ll=(26, 0, 0))),
            (15, pose_d(body=(-14, 0, 0), body_loc=(0, 0.28, -0.10), wl0=(14, 4, 24), wl1=(10, 6, 20),
                        n0=(-10, 0, 0), n1=(-6, 0, 0), n2=(-4, 0, 0), head=(6, 0, 0), jaw=-22,
                        t0=(10, -16, 0), t1=(8, -22, 0), t2=(6, -18, 0), t3=(4, -14, 0), ll=(12, 0, 0))),
            (22, pose_d(body=(0, 0, 0), body_loc=(0, 0, 0.04), wl0=(8, -10, -12), wl1=(4, 0, -8),
                        n0=(2, 0, 0), n1=(0, 0, 0), n2=(0, 0, 0), head=(-2, 0, 0), jaw=-10,
                        t0=(2, -4, 0), t1=(2, -6, 0), t2=(0, 4, 0), t3=(0, 6, 0))),
        ],
        # 5. STAGGER (28 frames = 0.93s posture break knockback & slumped recovery)
        "stagger": [
            (0, pose_d(body=(22, 12, 10), body_loc=(0, -0.45, 0.12), wl0=(-12, -26, -34), wl1=(-14, 0, -28),
                       n0=(22, -16, 8), n1=(18, -14, 6), n2=(12, -10, 0), head=(16, -12, 8), jaw=-40,
                       t0=(-12, 16, 0), t1=(-10, 18, 0), t2=(-6, 12, 0), t3=(-4, 10, 0))),
            (14, pose_d(body=(-18, -6, -6), body_loc=(0, -0.25, -0.46), wl0=(16, -18, 36), wl1=(12, 0, 32),
                        n0=(-20, 10, -6), n1=(-18, 8, -4), n2=(-14, 6, 0), head=(-16, 8, -4), jaw=-24,
                        t0=(14, -12, 0), t1=(12, -14, 0), t2=(8, -10, 0), t3=(6, -8, 0))),
            (28, pose_d(body=(-12, 0, -3), body_loc=(0, -0.12, -0.34), wl0=(12, -14, 28), wl1=(10, 0, 24),
                        n0=(-14, 4, -2), n1=(-12, 4, 0), n2=(-10, 2, 0), head=(-10, 2, 0), jaw=-16,
                        t0=(10, -6, 0), t1=(8, -6, 0), t2=(6, -4, 0), t3=(4, -4, 0))),
        ],
        # 6. DEFEAT (34 frames = 1.13s collapse onto ground, wings fold, neck droops)
        "defeat": [
            (0, pose_d(body=(-10, 0, 0), body_loc=(0, -0.10, -0.18), wl0=(10, -14, 20), wl1=(8, 0, 16),
                       n0=(-10, 0, 0), n1=(-8, 0, 0), n2=(-6, 0, 0), head=(-8, 0, 0), jaw=-26,
                       t0=(6, 0, 0), t1=(4, 0, 0), t2=(2, 0, 0), t3=(2, 0, 0))),
            (18, pose_d(body=(-24, 6, 12), body_loc=(0, -0.22, -0.78), wl0=(20, -28, 52), wl1=(18, -12, 48),
                        n0=(-22, 10, 8), n1=(-20, 12, 6), n2=(-16, 8, 4), head=(-18, 6, 10), jaw=-32,
                        t0=(14, -12, 0), t1=(10, -16, 0), t2=(6, -12, 0), t3=(4, -10, 0), ll=(34, 0, 0))),
            (34, pose_d(body=(-30, 8, 16), body_loc=(0, -0.28, -1.05), wl0=(24, -34, 64), wl1=(22, -18, 58),
                        n0=(-28, 12, 10), n1=(-24, 14, 8), n2=(-20, 10, 6), head=(-22, 8, 14), jaw=-12,
                        t0=(18, -16, 0), t1=(12, -20, 0), t2=(8, -16, 0), t3=(6, -12, 0), ll=(42, 0, 0))),
        ],
    }


def arachnid_clips():
    """Organic 8x3-joint tetrapod spider animations for arachnid.glb."""
    def pose_sp(body=(0, 0, 0), body_loc=(0, 0, 0), abd=(0, 0, 0), mand=12.0, leg_fn=None):
        d = {
            "body": (body, body_loc),
            "abdomen": (abd, None),
            "mand_l": ((0, -mand, 0), None),
            "mand_r": ((0, mand, 0), None),
        }
        for s_nm, sf in (("l", -1.0), ("r", 1.0)):
            for idx in range(4):
                hip_r, fem_r, tib_r = leg_fn(sf, idx) if leg_fn else ((0, 0, 0), (0, 0, 0), (0, 0, 0))
                d[f"leg_{s_nm}_{idx}_hip"] = (hip_r, None)
                d[f"leg_{s_nm}_{idx}_fem"] = (fem_r, None)
                d[f"leg_{s_nm}_{idx}_tib"] = (tib_r, None)
        return d

    def gait_legs(phase_rad, lift_deg, swing_deg):
        def _fn(sf, idx):
            # Alternating tetrapod gait: (L0, R1, L2, R3) vs (R0, L1, R2, L3)
            grp = 0.0 if ((idx % 2 == 0 and sf < 0) or (idx % 2 == 1 and sf > 0)) else math.pi
            ph = phase_rad + grp
            lift = max(0.0, math.sin(ph)) * lift_deg
            fwd = math.cos(ph) * swing_deg
            return ((0, sf * fwd, 0), (0, 0, sf * lift), (0, 0, -sf * lift * 0.55))
        return _fn

    def rear_legs(rear_amt, crouch_amt=0.0):
        def _fn(sf, idx):
            if idx == 0:
                return ((0, sf * 18 * rear_amt, 0), (0, 0, sf * (54 * rear_amt - 16 * crouch_amt)), (0, 0, -sf * (-24 * rear_amt)))
            if idx == 1:
                return ((0, sf * 12 * rear_amt, 0), (0, 0, sf * (34 * rear_amt - 16 * crouch_amt)), (0, 0, -sf * (-14 * rear_amt)))
            return ((0, -sf * 6 * rear_amt, 0), (0, 0, sf * (-12 * rear_amt - 14 * crouch_amt)), (0, 0, sf * (10 * rear_amt + 10 * crouch_amt)))
        return _fn

    def strike_legs():
        def _fn(sf, idx):
            if idx <= 1:
                return ((0, sf * 26, 0), (0, 0, sf * (-18 if idx == 0 else -10)), (0, 0, -sf * (22 if idx == 0 else 12)))
            return ((0, -sf * 14, 0), (0, 0, sf * (-8)), (0, 0, sf * 12))
        return _fn

    def defeat_legs(curl):
        def _fn(sf, idx):
            return ((0, sf * 8 * curl, 0), (0, 0, -sf * 32 * curl), (0, 0, sf * 44 * curl))
        return _fn

    return {
        "idle": [
            (0, pose_sp(body=(2, 0, 0), body_loc=(0, 0, 0.0), abd=(4, 0, 0), mand=10, leg_fn=gait_legs(0.0, 4, 2))),
            (20, pose_sp(body=(-3, 0, 0), body_loc=(0, 0, -0.09), abd=(-5, 0, 0), mand=22, leg_fn=gait_legs(math.pi, 4, 2))),
            (40, pose_sp(body=(2, 0, 0), body_loc=(0, 0, 0.0), abd=(4, 0, 0), mand=10, leg_fn=gait_legs(0.0, 4, 2))),
        ],
        "move": [
            (0, pose_sp(body=(4, 0, -3), body_loc=(0, 0, 0.04), abd=(-4, -5, 0), mand=18, leg_fn=gait_legs(0.0, 26, 16))),
            (7, pose_sp(body=(2, 0, 0), body_loc=(0, 0, -0.04), abd=(2, 0, 0), mand=24, leg_fn=gait_legs(math.pi * 0.5, 26, 16))),
            (14, pose_sp(body=(4, 0, 3), body_loc=(0, 0, 0.04), abd=(-4, 5, 0), mand=18, leg_fn=gait_legs(math.pi, 26, 16))),
            (21, pose_sp(body=(2, 0, 0), body_loc=(0, 0, -0.04), abd=(2, 0, 0), mand=24, leg_fn=gait_legs(math.pi * 1.5, 26, 16))),
            (28, pose_sp(body=(4, 0, -3), body_loc=(0, 0, 0.04), abd=(-4, -5, 0), mand=18, leg_fn=gait_legs(0.0, 26, 16))),
        ],
        "wind_attack": [
            (0, pose_sp(body=(2, 0, 0), body_loc=(0, 0, 0.0), abd=(2, 0, 0), mand=16, leg_fn=rear_legs(0.0))),
            (16, pose_sp(body=(34, 0, 0), body_loc=(0, -0.22, 0.56), abd=(-22, 0, 0), mand=40, leg_fn=rear_legs(0.92))),
            (28, pose_sp(body=(40, 0, 0), body_loc=(0, -0.28, 0.68), abd=(-26, 0, 0), mand=46, leg_fn=rear_legs(1.0))),
        ],
        "strike": [
            (0, pose_sp(body=(36, 0, 0), body_loc=(0, -0.20, 0.58), abd=(-24, 0, 0), mand=44, leg_fn=rear_legs(0.95))),
            (7, pose_sp(body=(-24, 0, 0), body_loc=(0, 0.55, -0.32), abd=(20, 0, 0), mand=-8, leg_fn=strike_legs())),
            (15, pose_sp(body=(-10, 0, 0), body_loc=(0, 0.22, -0.14), abd=(10, 0, 0), mand=24, leg_fn=rear_legs(0.0, 0.35))),
            (22, pose_sp(body=(0, 0, 0), body_loc=(0, 0, 0.0), abd=(2, 0, 0), mand=14, leg_fn=rear_legs(0.0))),
        ],
        "stagger": [
            (0, pose_sp(body=(26, 14, 14), body_loc=(0, -0.35, 0.16), abd=(-18, -10, 0), mand=34, leg_fn=rear_legs(0.55))),
            (14, pose_sp(body=(-16, -8, -10), body_loc=(0, -0.22, -0.44), abd=(14, 8, 0), mand=8, leg_fn=rear_legs(0.0, 0.90))),
            (26, pose_sp(body=(-10, 0, -4), body_loc=(0, -0.10, -0.28), abd=(8, 0, 0), mand=12, leg_fn=rear_legs(0.0, 0.55))),
        ],
        "defeat": [
            (0, pose_sp(body=(-10, 0, 6), body_loc=(0, -0.12, -0.22), abd=(8, 0, 0), mand=20, leg_fn=defeat_legs(0.35))),
            (18, pose_sp(body=(-22, 8, 18), body_loc=(0, -0.20, -0.68), abd=(18, 6, 0), mand=-6, leg_fn=defeat_legs(0.85))),
            (32, pose_sp(body=(-26, 10, 24), body_loc=(0, -0.24, -0.84), abd=(22, 8, 0), mand=-10, leg_fn=defeat_legs(1.0))),
        ],
    }


def eldritch_clips():
    """Hypnotic Ophanim gyro-ring & 8x3-joint writhing tentacle clips for eldritch.glb."""
    def pose_el(core=(0, 0, 0), core_loc=(0, 0, 0), eye=(0, 0, 0), r0=(0, 0, 0), r1=(0, 0, 0), r2=(0, 0, 0),
                tent_phase=0.0, tent_amp=22.0, splay=0.0, droop=0.0):
        d = {
            "core": (core, core_loc),
            "eye": (eye, None),
            "ring_0": (r0, None),
            "ring_1": (r1, None),
            "ring_2": (r2, None),
        }
        for ti in range(8):
            ang = ti * math.tau / 8.0
            ca, sa = math.cos(ang), math.sin(ang)
            for si in range(3):
                wv = math.sin(tent_phase - si * 0.95 + ti * 0.85) * tent_amp
                cv = math.cos(tent_phase - si * 0.85 + ti * 0.85) * tent_amp * 0.72
                rx = ca * splay + wv + droop * (12 + si * 8)
                rz = sa * splay + cv
                d[f"tent_{ti}_{si}"] = ((rx, 6 * math.sin(tent_phase + ti), rz), None)
        return d

    return {
        "idle": [
            (0, pose_el(core=(0, 0, 0), core_loc=(0, 0, 0.0), r0=(0, 0, 0), r1=(0, 0, 0), r2=(0, 0, 0), tent_phase=0.0, tent_amp=18, splay=6)),
            (15, pose_el(core=(4, 8, 4), core_loc=(0, 0, 0.24), r0=(45, 90, 20), r1=(-60, 25, 90), r2=(30, -90, -60), tent_phase=math.pi * 0.5, tent_amp=20, splay=10)),
            (30, pose_el(core=(0, 0, -4), core_loc=(0, 0, 0.06), r0=(90, 180, 40), r1=(-120, 50, 180), r2=(60, -180, -120), tent_phase=math.pi, tent_amp=18, splay=6)),
            (45, pose_el(core=(-4, -8, 0), core_loc=(0, 0, -0.18), r0=(135, 270, 20), r1=(-180, 25, 270), r2=(90, -270, -180), tent_phase=math.pi * 1.5, tent_amp=20, splay=10)),
            (60, pose_el(core=(0, 0, 0), core_loc=(0, 0, 0.0), r0=(180, 360, 0), r1=(-240, 0, 360), r2=(120, -360, -240), tent_phase=math.tau, tent_amp=18, splay=6)),
        ],
        "move": [
            (0, pose_el(core=(-12, 0, 0), core_loc=(0, 0, 0.14), r0=(0, 0, 0), r1=(0, 0, 0), r2=(0, 0, 0), tent_phase=0.0, tent_amp=26, splay=-14)),
            (16, pose_el(core=(-16, 8, 6), core_loc=(0, 0, 0.34), r0=(90, 180, 40), r1=(-120, 60, 180), r2=(80, -180, -120), tent_phase=math.pi, tent_amp=28, splay=-18)),
            (32, pose_el(core=(-12, 0, 0), core_loc=(0, 0, 0.14), r0=(180, 360, 0), r1=(-240, 0, 360), r2=(160, -360, -240), tent_phase=math.tau, tent_amp=26, splay=-14)),
        ],
        "wind_attack": [
            (0, pose_el(core=(4, 0, 0), core_loc=(0, 0, 0.10), r0=(0, 0, 0), r1=(0, 0, 0), r2=(0, 0, 0), tent_phase=0.0, tent_amp=22, splay=6)),
            (18, pose_el(core=(14, 0, 0), core_loc=(0, -0.28, 0.56), eye=(-10, 0, 0), r0=(25, 45, 25), r1=(-35, 35, 45), r2=(30, -45, -30), tent_phase=1.8, tent_amp=34, splay=-26)),
            (28, pose_el(core=(18, 0, 0), core_loc=(0, -0.36, 0.68), eye=(-12, 0, 0), r0=(10, 20, 10), r1=(-15, 15, 20), r2=(15, -20, -15), tent_phase=2.4, tent_amp=40, splay=-32)),
        ],
        "strike": [
            (0, pose_el(core=(16, 0, 0), core_loc=(0, -0.28, 0.58), r0=(10, 20, 10), r1=(-15, 15, 20), r2=(15, -20, -15), tent_phase=2.4, tent_amp=38, splay=-28)),
            (7, pose_el(core=(-18, 0, 0), core_loc=(0, 0.52, -0.18), eye=(12, 0, 0), r0=(120, 220, 80), r1=(-160, 90, 220), r2=(110, -220, -150), tent_phase=4.6, tent_amp=48, splay=44)),
            (15, pose_el(core=(-6, 0, 0), core_loc=(0, 0.18, 0.0), r0=(180, 310, 40), r1=(-210, 40, 310), r2=(140, -310, -210), tent_phase=5.6, tent_amp=30, splay=22)),
            (22, pose_el(core=(0, 0, 0), core_loc=(0, 0, 0.05), r0=(210, 360, 0), r1=(-240, 0, 360), r2=(160, -360, -240), tent_phase=math.tau, tent_amp=18, splay=8)),
        ],
        "stagger": [
            (0, pose_el(core=(22, 16, 18), core_loc=(0, -0.45, 0.20), eye=(-20, 18, 12), r0=(45, -35, 38), r1=(-40, 42, -30), r2=(35, 28, -42), tent_phase=1.2, tent_amp=42, splay=32)),
            (14, pose_el(core=(-16, -12, -14), core_loc=(0, -0.25, -0.42), eye=(14, -14, -8), r0=(-20, 15, -25), r1=(25, -20, 18), r2=(-18, -14, 24), tent_phase=3.4, tent_amp=26, splay=-10, droop=0.5)),
            (26, pose_el(core=(-8, -4, -6), core_loc=(0, -0.10, -0.24), eye=(6, -4, 0), r0=(-8, 6, -10), r1=(10, -8, 8), r2=(-8, -6, 10), tent_phase=4.5, tent_amp=18, splay=0, droop=0.3)),
        ],
        "defeat": [
            (0, pose_el(core=(-8, 0, 8), core_loc=(0, -0.12, -0.25), r0=(12, 20, 22), r1=(-18, -22, 14), r2=(16, -18, -24), tent_phase=1.0, tent_amp=20, splay=8, droop=0.35)),
            (18, pose_el(core=(-22, 12, 26), core_loc=(0, -0.20, -1.15), eye=(24, 10, 16), r0=(38, 14, 48), r1=(-44, -36, 22), r2=(32, -24, -46), tent_phase=2.2, tent_amp=10, splay=-16, droop=0.85)),
            (32, pose_el(core=(-28, 16, 34), core_loc=(0, -0.24, -1.55), eye=(32, 12, 22), r0=(48, 18, 62), r1=(-54, -46, 28), r2=(40, -28, -58), tent_phase=2.6, tent_amp=4, splay=-22, droop=1.0)),
        ],
    }


def empress_clips():
    """Regal floating celestial mirror-wing animations for empress.glb."""
    def pose_em(body=(0, 0, 0), body_loc=(0, 0, 0), head=(0, 0, 0), skirt=(0, 0, 0),
                al=(0, 0, 0), ar=None, halo_z=0.0, w_spread=0.0, w_pitch=0.0):
        if ar is None:
            ar = (al[0], -al[1], -al[2])
        d = {
            "body": (body, body_loc),
            "head": (head, None),
            "skirt": (skirt, None),
            "arm_l": (al, None),
            "arm_r": (ar, None),
            "halo": ((0, 0, halo_z), None),
        }
        for i in range(3):
            sp = w_spread + i * 4.0
            d[f"wing_l_{i}"] = ((w_pitch, -sp, -6.0 * (i - 1)), None)
            d[f"wing_r_{i}"] = ((w_pitch, sp, 6.0 * (i - 1)), None)
        return d

    return {
        "idle": [
            (0, pose_em(body=(2, 0, 0), body_loc=(0, 0, 0.0), head=(-2, 0, 0), al=(-10, 8, 12), halo_z=0, w_spread=8, w_pitch=2)),
            (22, pose_em(body=(-2, 0, 0), body_loc=(0, 0, 0.14), head=(2, 0, 0), al=(-18, 14, 18), halo_z=180, w_spread=18, w_pitch=-4)),
            (44, pose_em(body=(2, 0, 0), body_loc=(0, 0, 0.0), head=(-2, 0, 0), al=(-10, 8, 12), halo_z=360, w_spread=8, w_pitch=2)),
        ],
        "move": [
            (0, pose_em(body=(-10, 0, 0), body_loc=(0, 0, 0.16), head=(8, 0, 0), skirt=(12, 0, 0), al=(-8, -14, 22), halo_z=0, w_spread=-10, w_pitch=8)),
            (16, pose_em(body=(-12, 0, 0), body_loc=(0, 0, 0.28), head=(10, 0, 0), skirt=(16, 0, 0), al=(-12, -18, 26), halo_z=180, w_spread=-4, w_pitch=10)),
            (32, pose_em(body=(-10, 0, 0), body_loc=(0, 0, 0.16), head=(8, 0, 0), skirt=(12, 0, 0), al=(-8, -14, 22), halo_z=360, w_spread=-10, w_pitch=8)),
        ],
        "wind_attack": [
            (0, pose_em(body=(2, 0, 0), body_loc=(0, 0, 0.05), al=(-16, 12, 16), halo_z=0, w_spread=12)),
            (16, pose_em(body=(12, 0, 0), body_loc=(0, -0.14, 0.42), head=(-12, 0, 0), skirt=(-8, 0, 0), al=(-68, 24, 34), halo_z=160, w_spread=38, w_pitch=-12)),
            (28, pose_em(body=(16, 0, 0), body_loc=(0, -0.18, 0.52), head=(-16, 0, 0), skirt=(-10, 0, 0), al=(-78, 28, 38), halo_z=280, w_spread=46, w_pitch=-14)),
        ],
        "strike": [
            (0, pose_em(body=(14, 0, 0), body_loc=(0, -0.14, 0.44), head=(-14, 0, 0), al=(-74, 24, 34), halo_z=0, w_spread=42)),
            (8, pose_em(body=(-14, 0, 0), body_loc=(0, 0.34, 0.12), head=(10, 0, 0), skirt=(16, 0, 0), al=(24, 38, -14), halo_z=190, w_spread=-18, w_pitch=14)),
            (18, pose_em(body=(-4, 0, 0), body_loc=(0, 0.10, 0.06), head=(2, 0, 0), skirt=(6, 0, 0), al=(-4, 14, 8), halo_z=300, w_spread=8, w_pitch=2)),
            (24, pose_em(body=(0, 0, 0), body_loc=(0, 0, 0.02), head=(0, 0, 0), al=(-10, 8, 12), halo_z=360, w_spread=10)),
        ],
        "stagger": [
            (0, pose_em(body=(18, 12, 12), body_loc=(0, -0.28, 0.04), head=(14, -12, 8), al=(-28, -22, 32), halo_z=-45, w_spread=28)),
            (14, pose_em(body=(-16, -6, -8), body_loc=(0, -0.18, -0.28), head=(-16, 6, -6), al=(14, 10, 8), halo_z=-90, w_spread=-20, w_pitch=16)),
            (26, pose_em(body=(-10, 0, -4), body_loc=(0, -0.08, -0.18), head=(-10, 0, -2), al=(6, 8, 10), halo_z=-110, w_spread=-10, w_pitch=10)),
        ],
        "defeat": [
            (0, pose_em(body=(-8, 0, 4), body_loc=(0, -0.08, -0.12), head=(-10, 0, 4), al=(8, 6, 12), halo_z=0, w_spread=-8, w_pitch=10)),
            (18, pose_em(body=(-22, 8, 12), body_loc=(0, -0.16, -0.52), head=(-28, 8, 10), skirt=(22, 0, 0), al=(28, -12, 24), halo_z=-80, w_spread=-34, w_pitch=24)),
            (32, pose_em(body=(-28, 10, 16), body_loc=(0, -0.20, -0.68), head=(-36, 10, 14), skirt=(28, 0, 0), al=(36, -16, 28), halo_z=-120, w_spread=-42, w_pitch=30)),
        ],
    }


def bake_boss(filename, boss_key, clips_dict):
    path = os.path.join(BOSSES_DIR, filename)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    arm = next((o for o in bpy.data.objects if o.type == "ARMATURE"), None)
    assert arm is not None, f"No armature in {filename}"

    clamp_boss_emissions(boss_key)

    for act in list(bpy.data.actions):
        bpy.data.actions.remove(act, do_unlink=True)
    if arm.animation_data is None:
        arm.animation_data_create()
    for tr in list(arm.animation_data.nla_tracks):
        arm.animation_data.nla_tracks.remove(tr)
    arm.animation_data.action = None

    bpy.context.scene.render.fps = 30
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")

    bone_lookup = {pb.name.lower(): pb for pb in arm.pose.bones}

    for cname, frames in clips_dict.items():
        act = bpy.data.actions.new(name=cname)
        arm.animation_data.action = act
        for pb in arm.pose.bones:
            pb.rotation_mode = "QUATERNION"
            pb.rotation_quaternion = Quaternion((1, 0, 0, 0))
            pb.location = Vector((0, 0, 0))
        for fr, pose_d in frames:
            bpy.context.scene.frame_set(fr)
            for bkey, (rot_e, loc_v) in pose_d.items():
                pb = bone_lookup.get(bkey.lower())
                if not pb:
                    continue
                set_char_rot(pb, rot_e[0], rot_e[1], rot_e[2])
                pb.keyframe_insert(data_path="rotation_quaternion", frame=fr)
                if loc_v is not None:
                    set_char_loc(pb, loc_v[0], loc_v[1], loc_v[2])
                    pb.keyframe_insert(data_path="location", frame=fr)
        for fc in act.fcurves:
            for kp in fc.keyframe_points:
                kp.interpolation = "BEZIER"
                kp.handle_left_type = "AUTO_CLAMPED"
                kp.handle_right_type = "AUTO_CLAMPED"
        track = arm.animation_data.nla_tracks.new()
        track.name = cname
        strip = track.strips.new(cname, 0, act)
        strip.name = cname
        arm.animation_data.action = None

    # Reset pose to rest before export
    for pb in arm.pose.bones:
        pb.rotation_quaternion = Quaternion((1, 0, 0, 0))
        pb.location = Vector((0, 0, 0))
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        export_yup=True,
        export_apply=False,
        export_materials="EXPORT",
        export_skins=True,
        export_animations=True,
        export_nla_strips=True,
        export_nla_strips_merged_animation_name="",
        export_force_sampling=True,
        export_optimize_animation_size=True,
    )
    h = hashlib.sha256(open(path, "rb").read()).hexdigest()
    print(f"BAKED {filename:16s} size={os.path.getsize(path):8d} B  clips={len(clips_dict)}  sha256={h}")


if __name__ == "__main__":
    bake_boss("sky_wyvern.glb", "sky_wyvern", dragon_clips(has_neck2=True, has_tail3=True))
    bake_boss("arachnid.glb", "arachnid", arachnid_clips())
    bake_boss("eldritch.glb", "eldritch", eldritch_clips())
    bake_boss("dragon.glb", "dragon", dragon_clips(has_neck2=False, has_tail3=False))
    bake_boss("storm.glb", "storm", dragon_clips(has_neck2=False, has_tail3=False))
    bake_boss("empress.glb", "empress", empress_clips())
    print("WAVE16A_ALL_6_BOSSES_BAKED_OK")
