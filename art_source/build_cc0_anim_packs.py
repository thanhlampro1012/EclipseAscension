import bpy
import math
import os
from mathutils import Euler, Matrix, Quaternion, Vector

UAL_SRC = r"d:\GITHUB\EclipseAscension\_temp\downloads\AnimationLibrary_Godot_Standard.gltf"
OUT_UAL = r"d:\GITHUB\EclipseAscension\custom_assets\animations\quaternius_ual1_cc0.glb"
OUT_COMBOS = r"d:\GITHUB\EclipseAscension\custom_assets\animations\eclipse_sword_combos.glb"

KEEP_UAL_ACTIONS = {
    "Sword_Idle",
    "Idle_Loop",
    "Sprint_Loop",
    "Jog_Fwd_Loop",
    "Roll",
    "Jump_Start",
    "Jump_Loop",
    "Jump_Land",
    "Sword_Attack",
    "Spell_Simple_Shoot",
    "Hit_Chest",
    "Hit_Head",
    "Death01",
    "Dance_Loop",
}


def export_clean_ual():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=UAL_SRC)
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")

    # Remove unneeded non-combat actions (driving, swimming, pistol, sitting, etc.)
    for act in list(bpy.data.actions):
        base = act.name.split("|")[-1].split(".")[0]
        if base.endswith("_Rig"):
            base = base[:-4]
        if act.name not in KEEP_UAL_ACTIONS and base not in KEEP_UAL_ACTIONS:
            bpy.data.actions.remove(act, do_unlink=True)
        else:
            act.name = base

    # Clear NLA tracks and push every kept action cleanly so glTF exports all of them
    if arm.animation_data is None:
        arm.animation_data_create()
    for tr in list(arm.animation_data.nla_tracks):
        arm.animation_data.nla_tracks.remove(tr)

    kept = sorted(bpy.data.actions, key=lambda a: a.name)
    for act in kept:
        tr = arm.animation_data.nla_tracks.new()
        tr.name = act.name
        st = tr.strips.new(act.name, int(act.frame_range[0]), act)
        st.name = act.name
    arm.animation_data.action = None

    os.makedirs(os.path.dirname(OUT_UAL), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=OUT_UAL,
        export_format="GLB",
        export_animations=True,
        export_nla_strips=True,
        export_nla_strips_merged_animation_name="",
        export_force_sampling=True,
        export_optimize_animation_size=True,
        export_skins=True,
        export_def_bones=False,
    )
    print(f"EXPORTED UAL1: {OUT_UAL} ({len(kept)} clips)")


def set_char_rot(arm, pb, rx_deg, ry_deg, rz_deg):
    """Apply an intuitive character-space Euler delta (X=pitch fwd+, Y=yaw left+, Z=roll ccw+)
    in Blender's Z-up / -Y-forward character space onto any Rigify pose bone accurately."""
    # Character frame in Blender: +X = Character Left, -Y = Character Forward, +Z = Up.
    # Pitch forward (+rx) = rotate around +X; Yaw left (+ry) = rotate around +Z; Roll (+rz) = rotate around -Y.
    q_char = (
        Quaternion(Vector((0.0, 0.0, 1.0)), math.radians(ry_deg))
        @ Quaternion(Vector((1.0, 0.0, 0.0)), math.radians(rx_deg))
        @ Quaternion(Vector((0.0, -1.0, 0.0)), math.radians(rz_deg))
    )
    rest_q = pb.bone.matrix_local.to_3x3().to_quaternion().normalized()
    # Convert world/character delta rotation into pose-bone local delta: q_local = rest^-1 * q_char * rest
    q_local = (rest_q.inverted() @ q_char @ rest_q).normalized()
    pb.rotation_mode = "QUATERNION"
    pb.rotation_quaternion = q_local


def bake_sword_combos():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    src_rig = UAL_SRC if os.path.exists(UAL_SRC) else OUT_UAL
    bpy.ops.import_scene.gltf(filepath=src_rig)
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")

    # Remove all old actions & NLA tracks; keep the exact Rigify armature!
    for act in list(bpy.data.actions):
        bpy.data.actions.remove(act, do_unlink=True)
    if arm.animation_data is None:
        arm.animation_data_create()
    for tr in list(arm.animation_data.nla_tracks):
        arm.animation_data.nla_tracks.remove(tr)
    arm.animation_data.action = None

    # Remove helper meshes if any to keep animation pack super lightweight
    for obj in list(bpy.data.objects):
        if obj.type == "MESH":
            bpy.data.objects.remove(obj, do_unlink=True)

    bpy.context.scene.render.fps = 30

    # Canonical anime combat poses in Character Space (deg):
    # +X pitch = lean forward / raise arm forward; +Y yaw = turn left; +Z roll = tilt CCW
    # Remember in T-pose:
    #   upper_arm.R points -X (right): +Z roll lowers right arm toward body (-65..-75 deg = arms down!)
    #   upper_arm.L points +X (left):  -Z roll lowers left arm toward body (+65..+75 deg = arms down!)
    # Check: right arm (-X) rotated around -Y (forward): +angle around -Y moves -X -> +Z (UP), so -angle lowers arm!
    # Wait: cross(-Y, -X) = -Z! Let's verify: (0,-1,0) x (-1,0,0) = (0, 0, -1) = -Z (DOWN!).
    # So +rz (around -Y) moves Right arm (-X) DOWN (-Z), and Left arm (+X) UP (+Z)!
    # Therefore:
    #   Right arm LOWER = +rz (e.g. +58 deg), RAISE = -rz (e.g. -45 deg)
    #   Left arm LOWER  = -rz (e.g. -58 deg), RAISE = +rz (e.g. +45 deg)
    #   Right arm SWING FORWARD (-Y): cross(+Z, -X) = -Y! So +ry (around +Z) moves Right arm (-X) FORWARD (-Y)!
    #   Left arm SWING FORWARD (-Y):  cross(+Z, +X) = +Y (back), so -ry moves Left arm (+X) FORWARD (-Y)!
    #   Legs point -Z (down): cross(+X, -Z) = +Y (back)! So -rx swings thigh FORWARD (-Y), +rx swings thigh BACK (+Y)!
    #   Knee bend (shin points -Z, bends backward +Y): +rx bends knee BACKWARD naturally!
    #   Torso lean forward (-Y): +Z (up) rotated around +X: cross(+X, +Z) = -Y (FORWARD)! So +rx leans torso FORWARD!

    CLIPS = {
        "attack_1": {
            "frames": 18,
            "keys": [
                # 0: Coiled right-shoulder windup (anticipation)
                (0, {
                    "DEF-hips": (10, -34, 4),
                    "DEF-spine.001": (8, -22, 4),
                    "DEF-spine.002": (6, -24, 3),
                    "DEF-head": (-8, 52, -4),
                    "DEF-upper_arm.R": (-18, -32, -32),
                    "DEF-forearm.R": (-24, 48, 12),
                    "DEF-hand.R": (0, 12, -10),
                    "DEF-upper_arm.L": (12, -42, -42),
                    "DEF-forearm.L": (18, -56, -10),
                    "DEF-thigh.L": (-28, 8, -6),
                    "DEF-shin.L": (34, 0, 0),
                    "DEF-thigh.R": (24, -10, 8),
                    "DEF-shin.R": (26, 0, 0),
                }),
                # 6: Explosive diagonal right-to-left cleave across center!
                (6, {
                    "DEF-hips": (18, 28, -6),
                    "DEF-spine.001": (14, 24, -5),
                    "DEF-spine.002": (10, 26, -4),
                    "DEF-head": (-16, -48, 5),
                    "DEF-upper_arm.R": (16, 108, 34),
                    "DEF-forearm.R": (10, 26, 8),
                    "DEF-hand.R": (-14, 22, 16),
                    "DEF-upper_arm.L": (-14, 38, -56),
                    "DEF-forearm.L": (14, -44, 0),
                    "DEF-thigh.L": (-44, 6, -8),
                    "DEF-shin.L": (54, 0, 0),
                    "DEF-thigh.R": (34, -8, 10),
                    "DEF-shin.R": (22, 0, 0),
                }),
                # 11: Sharp follow-through extension on left hip
                (11, {
                    "DEF-hips": (15, 42, -5),
                    "DEF-spine.001": (12, 30, -4),
                    "DEF-spine.002": (8, 24, -3),
                    "DEF-head": (-14, -58, 4),
                    "DEF-upper_arm.R": (22, 124, 48),
                    "DEF-forearm.R": (6, 18, 6),
                    "DEF-hand.R": (-18, 26, 22),
                    "DEF-upper_arm.L": (-18, 48, -62),
                    "DEF-forearm.L": (12, -35, 0),
                    "DEF-thigh.L": (-38, 4, -6),
                    "DEF-shin.L": (46, 0, 0),
                    "DEF-thigh.R": (30, -6, 8),
                    "DEF-shin.R": (24, 0, 0),
                }),
                # 18: Clean combat recovery stance
                (18, {
                    "DEF-hips": (8, 10, 0),
                    "DEF-spine.001": (6, 8, 0),
                    "DEF-spine.002": (4, 6, 0),
                    "DEF-head": (-6, -16, 0),
                    "DEF-upper_arm.R": (8, 46, 46),
                    "DEF-forearm.R": (10, 44, 8),
                    "DEF-upper_arm.L": (8, -28, -56),
                    "DEF-forearm.L": (12, -38, 0),
                    "DEF-thigh.L": (-22, 4, -4),
                    "DEF-shin.L": (26, 0, 0),
                    "DEF-thigh.R": (16, -4, 4),
                    "DEF-shin.R": (20, 0, 0),
                }),
            ],
        },
        "attack_2": {
            "frames": 18,
            "keys": [
                # 0: Low left-hip coil (chains naturally out of attack_1 follow-through!)
                (0, {
                    "DEF-hips": (16, 44, -6),
                    "DEF-spine.001": (12, 32, -5),
                    "DEF-spine.002": (8, 28, -4),
                    "DEF-head": (-14, -64, 4),
                    "DEF-upper_arm.R": (20, 120, 46),
                    "DEF-forearm.R": (14, 34, 8),
                    "DEF-upper_arm.L": (-14, 38, -56),
                    "DEF-forearm.L": (16, -42, 0),
                    "DEF-thigh.L": (-32, 6, -6),
                    "DEF-shin.L": (40, 0, 0),
                    "DEF-thigh.R": (22, -6, 6),
                    "DEF-shin.R": (24, 0, 0),
                }),
                # 6: Rising reverse slash left-to-right!
                (6, {
                    "DEF-hips": (12, -32, 6),
                    "DEF-spine.001": (6, -26, 5),
                    "DEF-spine.002": (2, -28, 4),
                    "DEF-head": (-8, 54, -5),
                    "DEF-upper_arm.R": (-24, -12, -24),
                    "DEF-forearm.R": (-16, 22, 6),
                    "DEF-hand.R": (14, -18, -16),
                    "DEF-upper_arm.L": (16, -54, -42),
                    "DEF-forearm.L": (22, -48, 0),
                    "DEF-thigh.L": (22, 6, -6),
                    "DEF-shin.L": (24, 0, 0),
                    "DEF-thigh.R": (-42, -8, 8),
                    "DEF-shin.R": (50, 0, 0),
                }),
                # 11: Wide open right-high follow-through
                (11, {
                    "DEF-hips": (10, -44, 6),
                    "DEF-spine.001": (4, -32, 4),
                    "DEF-spine.002": (0, -28, 4),
                    "DEF-head": (-6, 62, -4),
                    "DEF-upper_arm.R": (-30, -34, -36),
                    "DEF-forearm.R": (-10, 18, 4),
                    "DEF-upper_arm.L": (12, -60, -48),
                    "DEF-forearm.L": (18, -42, 0),
                    "DEF-thigh.L": (24, 4, -6),
                    "DEF-shin.L": (28, 0, 0),
                    "DEF-thigh.R": (-38, -6, 8),
                    "DEF-shin.R": (46, 0, 0),
                }),
                # 18: Settle
                (18, {
                    "DEF-hips": (8, -14, 0),
                    "DEF-spine.001": (6, -10, 0),
                    "DEF-spine.002": (4, -8, 0),
                    "DEF-head": (-6, 20, 0),
                    "DEF-upper_arm.R": (6, 26, 44),
                    "DEF-forearm.R": (10, 42, 6),
                    "DEF-upper_arm.L": (8, -30, -56),
                    "DEF-forearm.L": (14, -36, 0),
                    "DEF-thigh.L": (-18, 4, -4),
                    "DEF-shin.L": (24, 0, 0),
                    "DEF-thigh.R": (16, -4, 4),
                    "DEF-shin.R": (22, 0, 0),
                }),
            ],
        },
        "attack_3": {
            "frames": 22,
            "keys": [
                # 0: Deep crouch wind-up for decisive finisher spin slash!
                (0, {
                    "DEF-hips": (20, -48, 5),
                    "DEF-spine.001": (16, -34, 4),
                    "DEF-spine.002": (12, -30, 4),
                    "DEF-head": (-18, 68, -4),
                    "DEF-upper_arm.R": (-10, -44, -18),
                    "DEF-forearm.R": (-12, 34, 8),
                    "DEF-upper_arm.L": (16, -54, -38),
                    "DEF-forearm.L": (24, -64, 0),
                    "DEF-thigh.L": (-46, 10, -8),
                    "DEF-shin.L": (58, 0, 0),
                    "DEF-thigh.R": (28, -12, 8),
                    "DEF-shin.R": (36, 0, 0),
                }),
                # 6: Full-body horizontal whip slash mid-arc
                (6, {
                    "DEF-hips": (24, 24, -8),
                    "DEF-spine.001": (18, 32, -6),
                    "DEF-spine.002": (14, 34, -5),
                    "DEF-head": (-22, -52, 6),
                    "DEF-upper_arm.R": (10, 96, 12),
                    "DEF-forearm.R": (6, 16, 4),
                    "DEF-hand.R": (-16, 30, 12),
                    "DEF-upper_arm.L": (-18, 54, -46),
                    "DEF-forearm.L": (10, -32, 0),
                    "DEF-thigh.L": (-54, 6, -10),
                    "DEF-shin.L": (64, 0, 0),
                    "DEF-thigh.R": (42, -8, 12),
                    "DEF-shin.R": (24, 0, 0),
                }),
                # 12: Dramatic low anime hero pose at end of slash
                (12, {
                    "DEF-hips": (22, 54, -8),
                    "DEF-spine.001": (18, 36, -6),
                    "DEF-spine.002": (12, 30, -4),
                    "DEF-head": (-20, -76, 6),
                    "DEF-upper_arm.R": (24, 134, 42),
                    "DEF-forearm.R": (8, 16, 4),
                    "DEF-upper_arm.L": (-24, 66, -52),
                    "DEF-forearm.L": (14, -26, 0),
                    "DEF-thigh.L": (-50, 6, -10),
                    "DEF-shin.L": (60, 0, 0),
                    "DEF-thigh.R": (38, -8, 10),
                    "DEF-shin.R": (26, 0, 0),
                }),
                # 22: Rise back to guard
                (22, {
                    "DEF-hips": (8, 8, 0),
                    "DEF-spine.001": (6, 6, 0),
                    "DEF-spine.002": (4, 4, 0),
                    "DEF-head": (-6, -12, 0),
                    "DEF-upper_arm.R": (8, 38, 48),
                    "DEF-forearm.R": (10, 44, 6),
                    "DEF-upper_arm.L": (8, -28, -56),
                    "DEF-forearm.L": (12, -38, 0),
                    "DEF-thigh.L": (-20, 4, -4),
                    "DEF-shin.L": (24, 0, 0),
                    "DEF-thigh.R": (16, -4, 4),
                    "DEF-shin.R": (20, 0, 0),
                }),
            ],
        },
        "heavy": {
            "frames": 24,
            "keys": [
                # 0: Dramatic high overhead two-handed raise (great anticipation!)
                (0, {
                    "DEF-hips": (-8, -14, 0),
                    "DEF-spine.001": (-12, -10, 0),
                    "DEF-spine.002": (-14, -8, 0),
                    "DEF-head": (12, 20, 0),
                    "DEF-upper_arm.R": (-24, 42, -74),
                    "DEF-forearm.R": (-16, 38, 18),
                    "DEF-hand.R": (18, 14, -10),
                    "DEF-upper_arm.L": (-20, -44, 70),
                    "DEF-forearm.L": (-14, -38, -14),
                    "DEF-thigh.L": (-22, 6, -6),
                    "DEF-shin.L": (28, 0, 0),
                    "DEF-thigh.R": (18, -6, 6),
                    "DEF-shin.R": (24, 0, 0),
                }),
                # 7: Peak tension before the drop
                (7, {
                    "DEF-hips": (-12, -18, 0),
                    "DEF-spine.001": (-16, -12, 0),
                    "DEF-spine.002": (-18, -10, 0),
                    "DEF-head": (14, 24, 0),
                    "DEF-upper_arm.R": (-34, 48, -82),
                    "DEF-forearm.R": (-20, 44, 20),
                    "DEF-upper_arm.L": (-28, -48, 76),
                    "DEF-forearm.L": (-16, -44, -16),
                    "DEF-thigh.L": (-18, 6, -6),
                    "DEF-shin.L": (22, 0, 0),
                    "DEF-thigh.R": (22, -6, 6),
                    "DEF-shin.R": (30, 0, 0),
                }),
                # 12: Thunderous overhead ground cleave impact!
                (12, {
                    "DEF-hips": (30, 18, -4),
                    "DEF-spine.001": (24, 14, -3),
                    "DEF-spine.002": (20, 12, -2),
                    "DEF-head": (-32, -26, 3),
                    "DEF-upper_arm.R": (28, 86, 48),
                    "DEF-forearm.R": (14, 24, 6),
                    "DEF-hand.R": (-28, 16, 12),
                    "DEF-upper_arm.L": (24, -76, -44),
                    "DEF-forearm.L": (12, -26, -6),
                    "DEF-thigh.L": (-56, 6, -8),
                    "DEF-shin.L": (68, 0, 0),
                    "DEF-thigh.R": (42, -8, 10),
                    "DEF-shin.R": (34, 0, 0),
                }),
                # 18: Hold the weight of the strike
                (18, {
                    "DEF-hips": (26, 22, -4),
                    "DEF-spine.001": (20, 16, -3),
                    "DEF-spine.002": (16, 12, -2),
                    "DEF-head": (-26, -30, 3),
                    "DEF-upper_arm.R": (26, 92, 54),
                    "DEF-forearm.R": (12, 20, 6),
                    "DEF-upper_arm.L": (20, -68, -50),
                    "DEF-forearm.L": (12, -28, -4),
                    "DEF-thigh.L": (-48, 6, -8),
                    "DEF-shin.L": (58, 0, 0),
                    "DEF-thigh.R": (36, -6, 8),
                    "DEF-shin.R": (30, 0, 0),
                }),
                # 24: Recover
                (24, {
                    "DEF-hips": (8, 0, 0),
                    "DEF-spine.001": (6, 0, 0),
                    "DEF-spine.002": (4, 0, 0),
                    "DEF-head": (-6, 0, 0),
                    "DEF-upper_arm.R": (8, 36, 48),
                    "DEF-forearm.R": (10, 44, 6),
                    "DEF-upper_arm.L": (8, -30, -56),
                    "DEF-forearm.L": (12, -38, 0),
                    "DEF-thigh.L": (-20, 4, -4),
                    "DEF-shin.L": (24, 0, 0),
                    "DEF-thigh.R": (16, -4, 4),
                    "DEF-shin.R": (20, 0, 0),
                }),
            ],
        },
        "parry": {
            "frames": 15,
            "keys": [
                # 0: Crisp angled blade deflection right in front of chest!
                (0, {
                    "DEF-hips": (14, -26, 4),
                    "DEF-spine.001": (10, -18, 3),
                    "DEF-spine.002": (8, -14, 3),
                    "DEF-head": (-12, 42, -3),
                    "DEF-upper_arm.R": (-16, 92, 20),
                    "DEF-forearm.R": (-26, 72, 24),
                    "DEF-hand.R": (12, -16, -24),
                    "DEF-upper_arm.L": (-8, -72, -32),
                    "DEF-forearm.L": (-18, -68, -16),
                    "DEF-thigh.L": (-36, 8, -8),
                    "DEF-shin.L": (46, 0, 0),
                    "DEF-thigh.R": (28, -8, 10),
                    "DEF-shin.R": (26, 0, 0),
                }),
                # 5: Explosive deflect snap outward!
                (5, {
                    "DEF-hips": (10, 14, -4),
                    "DEF-spine.001": (8, 14, -3),
                    "DEF-spine.002": (6, 14, -2),
                    "DEF-head": (-8, -28, 3),
                    "DEF-upper_arm.R": (-22, 44, -18),
                    "DEF-forearm.R": (-12, 32, 10),
                    "DEF-hand.R": (10, 16, -16),
                    "DEF-upper_arm.L": (8, -32, -52),
                    "DEF-forearm.L": (12, -46, 0),
                    "DEF-thigh.L": (-32, 6, -6),
                    "DEF-shin.L": (38, 0, 0),
                    "DEF-thigh.R": (22, -6, 8),
                    "DEF-shin.R": (24, 0, 0),
                }),
                # 15: Ready for counter riposte
                (15, {
                    "DEF-hips": (10, -12, 0),
                    "DEF-spine.001": (8, -8, 0),
                    "DEF-spine.002": (6, -6, 0),
                    "DEF-head": (-8, 18, 0),
                    "DEF-upper_arm.R": (4, 52, 40),
                    "DEF-forearm.R": (8, 52, 10),
                    "DEF-upper_arm.L": (8, -42, -50),
                    "DEF-forearm.L": (12, -48, 0),
                    "DEF-thigh.L": (-26, 6, -6),
                    "DEF-shin.L": (32, 0, 0),
                    "DEF-thigh.R": (18, -6, 6),
                    "DEF-shin.R": (22, 0, 0),
                }),
            ],
        },
        "guard": {
            "frames": 24,
            "keys": [
                (0, {
                    "DEF-hips": (14, -22, 2),
                    "DEF-spine.001": (10, -14, 2),
                    "DEF-spine.002": (8, -10, 2),
                    "DEF-head": (-12, 34, -2),
                    "DEF-upper_arm.R": (-10, 82, 26),
                    "DEF-forearm.R": (-20, 68, 22),
                    "DEF-upper_arm.L": (-4, -68, -36),
                    "DEF-forearm.L": (-14, -64, -14),
                    "DEF-thigh.L": (-34, 8, -8),
                    "DEF-shin.L": (42, 0, 0),
                    "DEF-thigh.R": (24, -8, 8),
                    "DEF-shin.R": (28, 0, 0),
                }),
                (12, {
                    "DEF-hips": (16, -22, 2),
                    "DEF-spine.001": (12, -14, 2),
                    "DEF-spine.002": (9, -10, 2),
                    "DEF-head": (-14, 34, -2),
                    "DEF-upper_arm.R": (-12, 84, 24),
                    "DEF-forearm.R": (-22, 70, 24),
                    "DEF-upper_arm.L": (-6, -70, -34),
                    "DEF-forearm.L": (-16, -66, -14),
                    "DEF-thigh.L": (-36, 8, -8),
                    "DEF-shin.L": (45, 0, 0),
                    "DEF-thigh.R": (26, -8, 8),
                    "DEF-shin.R": (30, 0, 0),
                }),
                (24, {
                    "DEF-hips": (14, -22, 2),
                    "DEF-spine.001": (10, -14, 2),
                    "DEF-spine.002": (8, -10, 2),
                    "DEF-head": (-12, 34, -2),
                    "DEF-upper_arm.R": (-10, 82, 26),
                    "DEF-forearm.R": (-20, 68, 22),
                    "DEF-upper_arm.L": (-4, -68, -36),
                    "DEF-forearm.L": (-14, -64, -14),
                    "DEF-thigh.L": (-34, 8, -8),
                    "DEF-shin.L": (42, 0, 0),
                    "DEF-thigh.R": (24, -8, 8),
                    "DEF-shin.R": (28, 0, 0),
                }),
            ],
        },
        "skill": {
            "frames": 22,
            "keys": [
                # 0: Iaijutsu crouch draw (hand at left hip, intense focus!)
                (0, {
                    "DEF-hips": (24, 34, -4),
                    "DEF-spine.001": (20, 22, -3),
                    "DEF-spine.002": (16, 18, -2),
                    "DEF-head": (-28, -54, 4),
                    "DEF-upper_arm.R": (16, 112, 44),
                    "DEF-forearm.R": (18, 56, 12),
                    "DEF-upper_arm.L": (12, -52, -46),
                    "DEF-forearm.L": (20, -60, 0),
                    "DEF-thigh.L": (-48, 8, -8),
                    "DEF-shin.L": (62, 0, 0),
                    "DEF-thigh.R": (32, -8, 8),
                    "DEF-shin.R": (38, 0, 0),
                }),
                # 7: Blazing lightning quick-draw slash across!
                (7, {
                    "DEF-hips": (16, -42, 8),
                    "DEF-spine.001": (12, -32, 6),
                    "DEF-spine.002": (8, -28, 5),
                    "DEF-head": (-14, 72, -6),
                    "DEF-upper_arm.R": (-22, -26, -22),
                    "DEF-forearm.R": (-12, 18, 6),
                    "DEF-hand.R": (16, -24, -18),
                    "DEF-upper_arm.L": (18, -62, -40),
                    "DEF-forearm.L": (22, -52, 0),
                    "DEF-thigh.L": (24, 6, -6),
                    "DEF-shin.L": (24, 0, 0),
                    "DEF-thigh.R": (-48, -10, 10),
                    "DEF-shin.R": (56, 0, 0),
                }),
                # 14: Hold dramatic aura burst
                (14, {
                    "DEF-hips": (12, -46, 6),
                    "DEF-spine.001": (8, -32, 5),
                    "DEF-spine.002": (4, -26, 4),
                    "DEF-head": (-10, 72, -5),
                    "DEF-upper_arm.R": (-26, -36, -28),
                    "DEF-forearm.R": (-8, 16, 4),
                    "DEF-upper_arm.L": (14, -58, -46),
                    "DEF-forearm.L": (18, -46, 0),
                    "DEF-thigh.L": (22, 4, -6),
                    "DEF-shin.L": (24, 0, 0),
                    "DEF-thigh.R": (-42, -8, 8),
                    "DEF-shin.R": (48, 0, 0),
                }),
                (22, {
                    "DEF-hips": (8, 0, 0),
                    "DEF-spine.001": (6, 0, 0),
                    "DEF-spine.002": (4, 0, 0),
                    "DEF-head": (-6, 0, 0),
                    "DEF-upper_arm.R": (8, 36, 48),
                    "DEF-forearm.R": (10, 44, 6),
                    "DEF-upper_arm.L": (8, -30, -56),
                    "DEF-forearm.L": (12, -38, 0),
                    "DEF-thigh.L": (-20, 4, -4),
                    "DEF-shin.L": (24, 0, 0),
                    "DEF-thigh.R": (16, -4, 4),
                    "DEF-shin.R": (20, 0, 0),
                }),
            ],
        },
        "ultimate": {
            "frames": 30,
            "keys": [
                # 0-12: Reference #5 Jingliu heroic moon-gathering stance (blade extended angled low-right, proud chin!)
                (0, {
                    "DEF-hips": (-4, -18, 2),
                    "DEF-spine.001": (-6, -12, 2),
                    "DEF-spine.002": (-8, -10, 2),
                    "DEF-head": (4, 28, -4),
                    "DEF-upper_arm.R": (8, 12, 28),
                    "DEF-forearm.R": (6, 16, 6),
                    "DEF-hand.R": (-10, 12, 8),
                    "DEF-upper_arm.L": (-14, -66, -34),
                    "DEF-forearm.L": (-22, -74, -10),
                    "DEF-thigh.L": (-16, 6, -5),
                    "DEF-shin.L": (18, 0, 0),
                    "DEF-thigh.R": (14, -6, 6),
                    "DEF-shin.R": (16, 0, 0),
                }),
                (12, {
                    "DEF-hips": (-8, -28, 4),
                    "DEF-spine.001": (-10, -18, 3),
                    "DEF-spine.002": (-10, -14, 3),
                    "DEF-head": (6, 40, -5),
                    "DEF-upper_arm.R": (-28, 32, -62),
                    "DEF-forearm.R": (-16, 36, 12),
                    "DEF-upper_arm.L": (-18, -74, -22),
                    "DEF-forearm.L": (-24, -76, -12),
                    "DEF-thigh.L": (-24, 8, -6),
                    "DEF-shin.L": (30, 0, 0),
                    "DEF-thigh.R": (20, -8, 6),
                    "DEF-shin.R": (26, 0, 0),
                }),
                # 19: Colossal eclipse cross-cleave unleash!
                (19, {
                    "DEF-hips": (26, 42, -8),
                    "DEF-spine.001": (20, 34, -6),
                    "DEF-spine.002": (16, 30, -5),
                    "DEF-head": (-26, -68, 6),
                    "DEF-upper_arm.R": (22, 130, 38),
                    "DEF-forearm.R": (8, 20, 6),
                    "DEF-hand.R": (-22, 28, 18),
                    "DEF-upper_arm.L": (-22, 56, -50),
                    "DEF-forearm.L": (12, -32, 0),
                    "DEF-thigh.L": (-54, 6, -10),
                    "DEF-shin.L": (64, 0, 0),
                    "DEF-thigh.R": (42, -8, 10),
                    "DEF-shin.R": (28, 0, 0),
                }),
                (30, {
                    "DEF-hips": (12, 16, -2),
                    "DEF-spine.001": (8, 12, -2),
                    "DEF-spine.002": (6, 8, -1),
                    "DEF-head": (-10, -24, 2),
                    "DEF-upper_arm.R": (10, 46, 46),
                    "DEF-forearm.R": (10, 42, 6),
                    "DEF-upper_arm.L": (8, -30, -56),
                    "DEF-forearm.L": (12, -38, 0),
                    "DEF-thigh.L": (-24, 4, -4),
                    "DEF-shin.L": (28, 0, 0),
                    "DEF-thigh.R": (18, -4, 4),
                    "DEF-shin.R": (22, 0, 0),
                }),
            ],
        },
        "clash": {
            "frames": 16,
            "keys": [
                # Intense two-handed blade-lock struggle (Astral Chain Ref #2!)
                (0, {
                    "DEF-hips": (20, -18, 4),
                    "DEF-spine.001": (16, -14, 3),
                    "DEF-spine.002": (12, -10, 3),
                    "DEF-head": (-20, 30, -4),
                    "DEF-upper_arm.R": (-16, 86, 18),
                    "DEF-forearm.R": (-24, 68, 22),
                    "DEF-upper_arm.L": (-14, -76, -24),
                    "DEF-forearm.L": (-20, -68, -18),
                    "DEF-thigh.L": (-44, 10, -10),
                    "DEF-shin.L": (56, 0, 0),
                    "DEF-thigh.R": (38, -10, 10),
                    "DEF-shin.R": (30, 0, 0),
                }),
                (8, {
                    "DEF-hips": (24, -10, 0),
                    "DEF-spine.001": (20, -8, 0),
                    "DEF-spine.002": (16, -6, 0),
                    "DEF-head": (-24, 18, 0),
                    "DEF-upper_arm.R": (-22, 92, 12),
                    "DEF-forearm.R": (-20, 62, 18),
                    "DEF-upper_arm.L": (-20, -82, -18),
                    "DEF-forearm.L": (-18, -62, -14),
                    "DEF-thigh.L": (-48, 10, -10),
                    "DEF-shin.L": (60, 0, 0),
                    "DEF-thigh.R": (42, -10, 10),
                    "DEF-shin.R": (34, 0, 0),
                }),
                (16, {
                    "DEF-hips": (20, -18, 4),
                    "DEF-spine.001": (16, -14, 3),
                    "DEF-spine.002": (12, -10, 3),
                    "DEF-head": (-20, 30, -4),
                    "DEF-upper_arm.R": (-16, 86, 18),
                    "DEF-forearm.R": (-24, 68, 22),
                    "DEF-upper_arm.L": (-14, -76, -24),
                    "DEF-forearm.L": (-20, -68, -18),
                    "DEF-thigh.L": (-44, 10, -10),
                    "DEF-shin.L": (56, 0, 0),
                    "DEF-thigh.R": (38, -10, 10),
                    "DEF-shin.R": (30, 0, 0),
                }),
            ],
        },
        "finisher": {
            "frames": 32,
            "keys": [
                # 0: Low blazing predator crouch (Execution start!)
                (0, {
                    "DEF-hips": (30, -34, 5),
                    "DEF-spine.001": (22, -24, 4),
                    "DEF-spine.002": (16, -20, 4),
                    "DEF-head": (-32, 54, -4),
                    "DEF-upper_arm.R": (10, -38, 12),
                    "DEF-forearm.R": (8, 26, 6),
                    "DEF-upper_arm.L": (-16, -68, -28),
                    "DEF-forearm.L": (-14, -56, 0),
                    "DEF-thigh.L": (-56, 8, -8),
                    "DEF-shin.L": (68, 0, 0),
                    "DEF-thigh.R": (40, -10, 10),
                    "DEF-shin.R": (34, 0, 0),
                }),
                # 9: First blazing horizontal tear through Boss
                (9, {
                    "DEF-hips": (22, 44, -8),
                    "DEF-spine.001": (16, 34, -6),
                    "DEF-spine.002": (12, 30, -5),
                    "DEF-head": (-22, -70, 6),
                    "DEF-upper_arm.R": (16, 128, 36),
                    "DEF-forearm.R": (6, 18, 4),
                    "DEF-upper_arm.L": (-22, 58, -50),
                    "DEF-forearm.L": (12, -34, 0),
                    "DEF-thigh.L": (-50, 6, -10),
                    "DEF-shin.L": (58, 0, 0),
                    "DEF-thigh.R": (38, -8, 10),
                    "DEF-shin.R": (26, 0, 0),
                }),
                # 17: Reverse vertical judgement cleave!
                (17, {
                    "DEF-hips": (14, -40, 8),
                    "DEF-spine.001": (10, -32, 6),
                    "DEF-spine.002": (6, -28, 5),
                    "DEF-head": (-14, 68, -6),
                    "DEF-upper_arm.R": (-28, -24, -30),
                    "DEF-forearm.R": (-12, 22, 6),
                    "DEF-upper_arm.L": (18, -60, -40),
                    "DEF-forearm.L": (18, -48, 0),
                    "DEF-thigh.L": (26, 6, -6),
                    "DEF-shin.L": (26, 0, 0),
                    "DEF-thigh.R": (-48, -10, 10),
                    "DEF-shin.R": (56, 0, 0),
                }),
                # 26-32: Cool slow-motion sheathing / standing blade-down pose behind Boss!
                (26, {
                    "DEF-hips": (4, -18, 0),
                    "DEF-spine.001": (2, -12, 0),
                    "DEF-spine.002": (0, -8, 0),
                    "DEF-head": (-4, 28, -3),
                    "DEF-upper_arm.R": (12, 18, 54),
                    "DEF-forearm.R": (10, 26, 6),
                    "DEF-upper_arm.L": (8, -24, -58),
                    "DEF-forearm.L": (12, -36, 0),
                    "DEF-thigh.L": (-14, 4, -4),
                    "DEF-shin.L": (16, 0, 0),
                    "DEF-thigh.R": (12, -4, 4),
                    "DEF-shin.R": (14, 0, 0),
                }),
                (32, {
                    "DEF-hips": (4, -18, 0),
                    "DEF-spine.001": (2, -12, 0),
                    "DEF-spine.002": (0, -8, 0),
                    "DEF-head": (-4, 28, -3),
                    "DEF-upper_arm.R": (12, 18, 54),
                    "DEF-forearm.R": (10, 26, 6),
                    "DEF-upper_arm.L": (8, -24, -58),
                    "DEF-forearm.L": (12, -36, 0),
                    "DEF-thigh.L": (-14, 4, -4),
                    "DEF-shin.L": (16, 0, 0),
                    "DEF-thigh.R": (12, -4, 4),
                    "DEF-shin.R": (14, 0, 0),
                }),
            ],
        },
        "dodge_fwd": {
            "frames": 14,
            "keys": [
                (0, {
                    "DEF-hips": (38, 12, -6),
                    "DEF-spine.001": (24, 10, -4),
                    "DEF-spine.002": (18, 6, 0),
                    "DEF-head": (-32, -12, 4),
                    "DEF-upper_arm.R": (-28, -24, 38),
                    "DEF-forearm.R": (-14, 24, 8),
                    "DEF-upper_arm.L": (26, -42, -38),
                    "DEF-forearm.L": (32, -52, 0),
                    "DEF-thigh.L": (-56, 4, -8),
                    "DEF-shin.L": (78, 0, 0),
                    "DEF-thigh.R": (46, -6, 8),
                    "DEF-shin.R": (32, 0, 0),
                }),
                (6, {
                    "DEF-hips": (46, -10, 6),
                    "DEF-spine.001": (28, -8, 4),
                    "DEF-spine.002": (20, -6, 0),
                    "DEF-head": (-38, 12, -4),
                    "DEF-upper_arm.R": (-38, -42, 42),
                    "DEF-forearm.R": (-16, 20, 6),
                    "DEF-upper_arm.L": (18, -32, -48),
                    "DEF-forearm.L": (24, -44, 0),
                    "DEF-thigh.L": (42, 4, -6),
                    "DEF-shin.L": (36, 0, 0),
                    "DEF-thigh.R": (-62, -6, 8),
                    "DEF-shin.R": (82, 0, 0),
                }),
                (14, {
                    "DEF-hips": (14, 0, 0),
                    "DEF-spine.001": (8, 0, 0),
                    "DEF-spine.002": (6, 0, 0),
                    "DEF-head": (-10, 0, 0),
                    "DEF-upper_arm.R": (8, 36, 46),
                    "DEF-forearm.R": (10, 38, 6),
                    "DEF-upper_arm.L": (8, -28, -54),
                    "DEF-forearm.L": (14, -38, 0),
                    "DEF-thigh.L": (-24, 4, -4),
                    "DEF-shin.L": (30, 0, 0),
                    "DEF-thigh.R": (18, -4, 4),
                    "DEF-shin.R": (22, 0, 0),
                }),
            ],
        },
        "dodge_back": {
            "frames": 14,
            "keys": [
                (0, {
                    "DEF-hips": (-18, 12, 0),
                    "DEF-spine.001": (-16, 8, 0),
                    "DEF-spine.002": (-10, 6, 0),
                    "DEF-head": (18, -10, 0),
                    "DEF-upper_arm.R": (22, 62, 22),
                    "DEF-forearm.R": (20, 48, 8),
                    "DEF-upper_arm.L": (24, -56, -24),
                    "DEF-forearm.L": (28, -52, 0),
                    "DEF-thigh.L": (-48, 6, -6),
                    "DEF-shin.L": (68, 0, 0),
                    "DEF-thigh.R": (-28, -6, 6),
                    "DEF-shin.R": (46, 0, 0),
                }),
                (7, {
                    "DEF-hips": (22, -10, 0),
                    "DEF-spine.001": (16, -6, 0),
                    "DEF-spine.002": (10, -4, 0),
                    "DEF-head": (-16, 8, 0),
                    "DEF-upper_arm.R": (16, 48, 34),
                    "DEF-forearm.R": (18, 44, 8),
                    "DEF-upper_arm.L": (18, -44, -36),
                    "DEF-forearm.L": (24, -46, 0),
                    "DEF-thigh.L": (-42, 4, -6),
                    "DEF-shin.L": (56, 0, 0),
                    "DEF-thigh.R": (26, -6, 6),
                    "DEF-shin.R": (30, 0, 0),
                }),
                (14, {
                    "DEF-hips": (10, 0, 0),
                    "DEF-spine.001": (6, 0, 0),
                    "DEF-spine.002": (4, 0, 0),
                    "DEF-head": (-6, 0, 0),
                    "DEF-upper_arm.R": (8, 36, 46),
                    "DEF-forearm.R": (10, 38, 6),
                    "DEF-upper_arm.L": (8, -28, -54),
                    "DEF-forearm.L": (14, -38, 0),
                    "DEF-thigh.L": (-20, 4, -4),
                    "DEF-shin.L": (24, 0, 0),
                    "DEF-thigh.R": (14, -4, 4),
                    "DEF-shin.R": (18, 0, 0),
                }),
            ],
        },
        "dodge_left": {
            "frames": 14,
            "keys": [
                (0, {
                    "DEF-hips": (18, 22, -26),
                    "DEF-spine.001": (14, 16, -18),
                    "DEF-spine.002": (8, 12, -12),
                    "DEF-head": (-14, -26, 22),
                    "DEF-upper_arm.R": (14, 68, 26),
                    "DEF-forearm.R": (18, 46, 10),
                    "DEF-upper_arm.L": (-18, 18, -32),
                    "DEF-forearm.L": (18, -38, 0),
                    "DEF-thigh.L": (-42, 14, -22),
                    "DEF-shin.L": (58, 0, 0),
                    "DEF-thigh.R": (18, -10, 26),
                    "DEF-shin.R": (28, 0, 0),
                }),
                (7, {
                    "DEF-hips": (16, 14, -14),
                    "DEF-spine.001": (10, 10, -10),
                    "DEF-spine.002": (6, 8, -6),
                    "DEF-head": (-12, -16, 12),
                    "DEF-upper_arm.R": (10, 52, 38),
                    "DEF-forearm.R": (14, 42, 8),
                    "DEF-upper_arm.L": (-8, 10, -46),
                    "DEF-forearm.L": (16, -40, 0),
                    "DEF-thigh.L": (-36, 8, -12),
                    "DEF-shin.L": (46, 0, 0),
                    "DEF-thigh.R": (18, -6, 14),
                    "DEF-shin.R": (24, 0, 0),
                }),
                (14, {
                    "DEF-hips": (8, 0, 0),
                    "DEF-spine.001": (6, 0, 0),
                    "DEF-spine.002": (4, 0, 0),
                    "DEF-head": (-6, 0, 0),
                    "DEF-upper_arm.R": (8, 36, 46),
                    "DEF-forearm.R": (10, 38, 6),
                    "DEF-upper_arm.L": (8, -28, -54),
                    "DEF-forearm.L": (14, -38, 0),
                    "DEF-thigh.L": (-20, 4, -4),
                    "DEF-shin.L": (24, 0, 0),
                    "DEF-thigh.R": (14, -4, 4),
                    "DEF-shin.R": (18, 0, 0),
                }),
            ],
        },
        "dodge_right": {
            "frames": 14,
            "keys": [
                (0, {
                    "DEF-hips": (18, -22, 26),
                    "DEF-spine.001": (14, -16, 18),
                    "DEF-spine.002": (8, -12, 12),
                    "DEF-head": (-14, 26, -22),
                    "DEF-upper_arm.R": (-16, -22, 32),
                    "DEF-forearm.R": (10, 36, 8),
                    "DEF-upper_arm.L": (16, -64, -28),
                    "DEF-forearm.L": (22, -48, 0),
                    "DEF-thigh.L": (18, 10, -26),
                    "DEF-shin.L": (28, 0, 0),
                    "DEF-thigh.R": (-42, -14, 22),
                    "DEF-shin.R": (58, 0, 0),
                }),
                (7, {
                    "DEF-hips": (16, -14, 14),
                    "DEF-spine.001": (10, -10, 10),
                    "DEF-spine.002": (6, -8, 6),
                    "DEF-head": (-12, 16, -12),
                    "DEF-upper_arm.R": (-6, -8, 42),
                    "DEF-forearm.R": (12, 38, 8),
                    "DEF-upper_arm.L": (12, -48, -42),
                    "DEF-forearm.L": (18, -42, 0),
                    "DEF-thigh.L": (18, 6, -14),
                    "DEF-shin.L": (24, 0, 0),
                    "DEF-thigh.R": (-36, -8, 12),
                    "DEF-shin.R": (46, 0, 0),
                }),
                (14, {
                    "DEF-hips": (8, 0, 0),
                    "DEF-spine.001": (6, 0, 0),
                    "DEF-spine.002": (4, 0, 0),
                    "DEF-head": (-6, 0, 0),
                    "DEF-upper_arm.R": (8, 36, 46),
                    "DEF-forearm.R": (10, 38, 6),
                    "DEF-upper_arm.L": (8, -28, -54),
                    "DEF-forearm.L": (14, -38, 0),
                    "DEF-thigh.L": (-20, 4, -4),
                    "DEF-shin.L": (24, 0, 0),
                    "DEF-thigh.R": (14, -4, 4),
                    "DEF-shin.R": (18, 0, 0),
                }),
            ],
        },
        "air_1": {
            "frames": 15,
            "keys": [
                (0, {
                    "DEF-hips": (16, -32, 10),
                    "DEF-spine.001": (12, -22, 6),
                    "DEF-spine.002": (8, -24, 4),
                    "DEF-head": (-12, 46, -8),
                    "DEF-upper_arm.R": (-28, -36, -34),
                    "DEF-forearm.R": (-18, 42, 8),
                    "DEF-upper_arm.L": (16, -42, -26),
                    "DEF-forearm.L": (22, -46, 0),
                    "DEF-thigh.L": (-54, 12, -10),
                    "DEF-shin.L": (82, 0, 0),
                    "DEF-thigh.R": (-18, -8, 12),
                    "DEF-shin.R": (36, 0, 0),
                }),
                (5, {
                    "DEF-hips": (22, 36, -12),
                    "DEF-spine.001": (14, 28, -8),
                    "DEF-spine.002": (10, 26, -6),
                    "DEF-head": (-16, -52, 8),
                    "DEF-upper_arm.R": (18, 118, 30),
                    "DEF-forearm.R": (8, 20, 6),
                    "DEF-hand.R": (-16, 22, 16),
                    "DEF-upper_arm.L": (-16, 42, -42),
                    "DEF-forearm.L": (16, -38, 0),
                    "DEF-thigh.L": (-36, 8, -8),
                    "DEF-shin.L": (64, 0, 0),
                    "DEF-thigh.R": (-52, -10, 10),
                    "DEF-shin.R": (78, 0, 0),
                }),
                (15, {
                    "DEF-hips": (14, 24, -6),
                    "DEF-spine.001": (10, 18, -4),
                    "DEF-spine.002": (6, 14, -3),
                    "DEF-head": (-10, -32, 4),
                    "DEF-upper_arm.R": (14, 96, 40),
                    "DEF-forearm.R": (10, 26, 6),
                    "DEF-upper_arm.L": (-10, 26, -46),
                    "DEF-forearm.L": (16, -40, 0),
                    "DEF-thigh.L": (-44, 6, -6),
                    "DEF-shin.L": (68, 0, 0),
                    "DEF-thigh.R": (-24, -6, 6),
                    "DEF-shin.R": (44, 0, 0),
                }),
            ],
        },
        "air_2": {
            "frames": 15,
            "keys": [
                (0, {
                    "DEF-hips": (18, 42, -10),
                    "DEF-spine.001": (12, 28, -6),
                    "DEF-spine.002": (8, 24, -4),
                    "DEF-head": (-12, -52, 6),
                    "DEF-upper_arm.R": (20, 116, 38),
                    "DEF-forearm.R": (12, 30, 8),
                    "DEF-upper_arm.L": (-14, 34, -44),
                    "DEF-forearm.L": (18, -42, 0),
                    "DEF-thigh.L": (-48, 8, -8),
                    "DEF-shin.L": (72, 0, 0),
                    "DEF-thigh.R": (-24, -8, 8),
                    "DEF-shin.R": (46, 0, 0),
                }),
                (6, {
                    "DEF-hips": (14, -46, 14),
                    "DEF-spine.001": (8, -34, 10),
                    "DEF-spine.002": (4, -30, 8),
                    "DEF-head": (-8, 62, -10),
                    "DEF-upper_arm.R": (-34, -22, -32),
                    "DEF-forearm.R": (-14, 24, 6),
                    "DEF-hand.R": (14, -20, -16),
                    "DEF-upper_arm.L": (22, -58, -28),
                    "DEF-forearm.L": (24, -44, 0),
                    "DEF-thigh.L": (-24, 8, -8),
                    "DEF-shin.L": (48, 0, 0),
                    "DEF-thigh.R": (-58, -12, 12),
                    "DEF-shin.R": (84, 0, 0),
                }),
                (15, {
                    "DEF-hips": (12, -18, 6),
                    "DEF-spine.001": (8, -12, 4),
                    "DEF-spine.002": (4, -8, 2),
                    "DEF-head": (-8, 24, -4),
                    "DEF-upper_arm.R": (-18, -8, -12),
                    "DEF-forearm.R": (-8, 28, 6),
                    "DEF-upper_arm.L": (14, -38, -38),
                    "DEF-forearm.L": (18, -42, 0),
                    "DEF-thigh.L": (-36, 6, -6),
                    "DEF-shin.L": (56, 0, 0),
                    "DEF-thigh.R": (-34, -6, 6),
                    "DEF-shin.R": (54, 0, 0),
                }),
            ],
        },
        "plunge": {
            "frames": 24,
            "keys": [
                # 0: High airborne meteor windup raising blade overhead
                (0, {
                    "DEF-hips": (-12, -16, 0),
                    "DEF-spine.001": (-16, -12, 0),
                    "DEF-spine.002": (-12, -8, 0),
                    "DEF-head": (22, 18, 0),
                    "DEF-upper_arm.R": (-42, 18, -76),
                    "DEF-forearm.R": (-18, 48, 12),
                    "DEF-upper_arm.L": (-34, -18, 68),
                    "DEF-forearm.L": (-14, -44, -12),
                    "DEF-thigh.L": (-58, 8, -8),
                    "DEF-shin.L": (86, 0, 0),
                    "DEF-thigh.R": (-32, -8, 8),
                    "DEF-shin.R": (58, 0, 0),
                }),
                # 8: Vertical meteor dive spear-downward!
                (8, {
                    "DEF-hips": (38, 12, 0),
                    "DEF-spine.001": (26, 8, 0),
                    "DEF-spine.002": (18, 6, 0),
                    "DEF-head": (-32, -14, 0),
                    "DEF-upper_arm.R": (46, 54, 24),
                    "DEF-forearm.R": (16, 18, 6),
                    "DEF-hand.R": (-24, 14, 10),
                    "DEF-upper_arm.L": (38, -48, -28),
                    "DEF-forearm.L": (18, -22, -6),
                    "DEF-thigh.L": (-48, 6, -8),
                    "DEF-shin.L": (72, 0, 0),
                    "DEF-thigh.R": (28, -6, 8),
                    "DEF-shin.R": (40, 0, 0),
                }),
                # 14: Superhero ground-impact knee slam driving blade into earth!
                (14, {
                    "DEF-hips": (34, 18, -4),
                    "DEF-spine.001": (24, 14, -3),
                    "DEF-spine.002": (16, 10, -2),
                    "DEF-head": (-28, -22, 3),
                    "DEF-upper_arm.R": (42, 62, 48),
                    "DEF-forearm.R": (12, 16, 6),
                    "DEF-hand.R": (-28, 18, 12),
                    "DEF-upper_arm.L": (-18, 36, -48),
                    "DEF-forearm.L": (16, -34, 0),
                    "DEF-thigh.L": (-68, 6, -10),
                    "DEF-shin.L": (92, 0, 0),
                    "DEF-thigh.R": (36, -8, 10),
                    "DEF-shin.R": (58, 0, 0),
                }),
                # 24: Rise smoothly back to combat stance
                (24, {
                    "DEF-hips": (10, 4, 0),
                    "DEF-spine.001": (6, 2, 0),
                    "DEF-spine.002": (4, 2, 0),
                    "DEF-head": (-6, -4, 0),
                    "DEF-upper_arm.R": (8, 36, 46),
                    "DEF-forearm.R": (10, 38, 6),
                    "DEF-upper_arm.L": (8, -28, -54),
                    "DEF-forearm.L": (14, -38, 0),
                    "DEF-thigh.L": (-22, 4, -4),
                    "DEF-shin.L": (26, 0, 0),
                    "DEF-thigh.R": (16, -4, 4),
                    "DEF-shin.R": (20, 0, 0),
                }),
            ],
        },
    }

    all_bones = [
        "DEF-hips", "DEF-spine.001", "DEF-spine.002", "DEF-spine.003", "DEF-neck", "DEF-head",
        "DEF-shoulder.L", "DEF-upper_arm.L", "DEF-forearm.L", "DEF-hand.L",
        "DEF-shoulder.R", "DEF-upper_arm.R", "DEF-forearm.R", "DEF-hand.R",
        "DEF-thigh.L", "DEF-shin.L", "DEF-foot.L",
        "DEF-thigh.R", "DEF-shin.R", "DEF-foot.R",
    ]

    for cname, spec in CLIPS.items():
        act = bpy.data.actions.new(name=cname)
        arm.animation_data.action = act
        for fr, pose_map in spec["keys"]:
            bpy.context.scene.frame_set(fr)
            for bn in all_bones:
                pb = arm.pose.bones.get(bn)
                if not pb:
                    continue
                deg = pose_map.get(bn, (0.0, 0.0, 0.0))
                set_char_rot(arm, pb, deg[0], deg[1], deg[2])
                pb.keyframe_insert(data_path="rotation_quaternion", frame=fr)
        for fc in act.fcurves:
            for kp in fc.keyframe_points:
                kp.interpolation = "BEZIER"
                kp.handle_left_type = "AUTO_CLAMPED"
                kp.handle_right_type = "AUTO_CLAMPED"
        tr = arm.animation_data.nla_tracks.new()
        tr.name = cname
        st = tr.strips.new(cname, 0, act)
        st.name = cname
    arm.animation_data.action = None

    os.makedirs(os.path.dirname(OUT_COMBOS), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=OUT_COMBOS,
        export_format="GLB",
        export_animations=True,
        export_nla_strips=True,
        export_nla_strips_merged_animation_name="",
        export_force_sampling=True,
        export_optimize_animation_size=True,
        export_skins=True,
        export_def_bones=False,
    )
    print(f"EXPORTED COMBOS: {OUT_COMBOS} ({len(CLIPS)} clips)")


if __name__ == "__main__":
    if os.path.exists(UAL_SRC):
        export_clean_ual()
    bake_sword_combos()
