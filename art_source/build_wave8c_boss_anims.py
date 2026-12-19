"""
Wave-8C-1 — 8 Bespoke Humanoid Boss Animations (Blender 4.3.2)
Bakes heavy, imposing boss combat animations onto the UAL1 Rigify armature
and exports: custom_assets/animations/eclipse_boss_arts.glb

Clips (heavy boss body language contrasting with agile hero):
  1. boss_idle         : Menacing wide-stance breathing guard (greatsword/odachi poised)
  2. boss_march        : Heavy deliberate stalk advance with shoulder roll
  3. boss_wind_heavy   : Towering overhead charge windup -> crushing cleave slam
  4. boss_slash_sweep  : Wide horizontal sweeping execution arc
  5. boss_lance_rush   : Low bull-charge thrust across the arena
  6. boss_stagger      : Heavy recoil, knee buckle, torso hunched (posture break!)
  7. boss_phase2_roar  : Skyward head-back roar with arms thrown wide (Phase II awakening)
  8. boss_defeat       : Collapse onto one knee -> head bowed in defeat

100% original procedural keyframe animation (CC0 / Project Original).
"""
import bpy
import hashlib
import math
import os
from mathutils import Quaternion, Vector

ROOT = r"d:\GITHUB\EclipseAscension\custom_assets\animations"
SRC_RIG = os.path.join(ROOT, "quaternius_ual1_cc0.glb")
OUT_PACK = os.path.join(ROOT, "eclipse_boss_arts.glb")


def set_char_rot(pb, rx_deg, ry_deg, rz_deg):
    q_char = (
        Quaternion(Vector((0.0, 0.0, 1.0)), math.radians(ry_deg))
        @ Quaternion(Vector((1.0, 0.0, 0.0)), math.radians(rx_deg))
        @ Quaternion(Vector((0.0, -1.0, 0.0)), math.radians(rz_deg))
    )
    rest_q = pb.bone.matrix_local.to_3x3().to_quaternion().normalized()
    q_local = (rest_q.inverted() @ q_char @ rest_q).normalized()
    pb.rotation_mode = "QUATERNION"
    pb.rotation_quaternion = q_local


def bake_boss_arts():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=SRC_RIG)
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    for act in list(bpy.data.actions):
        bpy.data.actions.remove(act, do_unlink=True)
    if arm.animation_data is None:
        arm.animation_data_create()
    for tr in list(arm.animation_data.nla_tracks):
        arm.animation_data.nla_tracks.remove(tr)
    arm.animation_data.action = None
    for obj in list(bpy.data.objects):
        if obj.type == "MESH":
            bpy.data.objects.remove(obj, do_unlink=True)

    bpy.context.scene.render.fps = 30

    CLIPS = {
        # 1. BOSS_IDLE — Imposing wide guard, weapon low-right, subtle heavy breath
        "boss_idle": [
            (0, {
                "DEF-hips": (6, -16, 0), "DEF-spine.001": (6, -8, 0), "DEF-spine.002": (4, -6, 0), "DEF-head": (-8, 22, 0),
                "DEF-upper_arm.R": (22, -26, 26), "DEF-forearm.R": (26, 24, 0), "DEF-hand.R": (0, 8, -12),
                "DEF-upper_arm.L": (14, 18, -28), "DEF-forearm.L": (18, -20, 0),
                "DEF-thigh.L": (-14, 10, -8), "DEF-shin.L": (18, 0, 0), "DEF-thigh.R": (10, -10, 8), "DEF-shin.R": (16, 0, 0),
            }),
            (22, {
                "DEF-hips": (9, -18, 0), "DEF-spine.001": (10, -10, 0), "DEF-spine.002": (8, -6, 0), "DEF-head": (-12, 24, 0),
                "DEF-upper_arm.R": (26, -28, 30), "DEF-forearm.R": (30, 26, 0), "DEF-hand.R": (2, 10, -14),
                "DEF-upper_arm.L": (18, 20, -32), "DEF-forearm.L": (22, -22, 0),
                "DEF-thigh.L": (-16, 10, -8), "DEF-shin.L": (22, 0, 0), "DEF-thigh.R": (12, -10, 8), "DEF-shin.R": (20, 0, 0),
            }),
            (44, {
                "DEF-hips": (6, -16, 0), "DEF-spine.001": (6, -8, 0), "DEF-spine.002": (4, -6, 0), "DEF-head": (-8, 22, 0),
                "DEF-upper_arm.R": (22, -26, 26), "DEF-forearm.R": (26, 24, 0), "DEF-hand.R": (0, 8, -12),
                "DEF-upper_arm.L": (14, 18, -28), "DEF-forearm.L": (18, -20, 0),
                "DEF-thigh.L": (-14, 10, -8), "DEF-shin.L": (18, 0, 0), "DEF-thigh.R": (10, -10, 8), "DEF-shin.R": (16, 0, 0),
            }),
        ],
        # 2. BOSS_MARCH — Heavy slow stalking stride
        "boss_march": [
            (0, {
                "DEF-hips": (14, -14, -4), "DEF-spine.001": (12, 10, 0), "DEF-spine.002": (8, 8, 0), "DEF-head": (-14, -10, 0),
                "DEF-upper_arm.R": (28, -28, 32), "DEF-forearm.R": (22, 24, 0),
                "DEF-upper_arm.L": (-18, 20, -24), "DEF-forearm.L": (24, -22, 0),
                "DEF-thigh.L": (-34, 6, -6), "DEF-shin.L": (24, 0, 0), "DEF-thigh.R": (26, -6, 6), "DEF-shin.R": (36, 0, 0),
            }),
            (15, {
                "DEF-hips": (14, 14, 4), "DEF-spine.001": (12, -10, 0), "DEF-spine.002": (8, -8, 0), "DEF-head": (-14, 10, 0),
                "DEF-upper_arm.R": (34, -22, 28), "DEF-forearm.R": (26, 20, 0),
                "DEF-upper_arm.L": (24, 16, -28), "DEF-forearm.L": (20, -18, 0),
                "DEF-thigh.L": (26, 6, -6), "DEF-shin.L": (36, 0, 0), "DEF-thigh.R": (-34, -6, 6), "DEF-shin.R": (24, 0, 0),
            }),
            (30, {
                "DEF-hips": (14, -14, -4), "DEF-spine.001": (12, 10, 0), "DEF-spine.002": (8, 8, 0), "DEF-head": (-14, -10, 0),
                "DEF-upper_arm.R": (28, -28, 32), "DEF-forearm.R": (22, 24, 0),
                "DEF-upper_arm.L": (-18, 20, -24), "DEF-forearm.L": (24, -22, 0),
                "DEF-thigh.L": (-34, 6, -6), "DEF-shin.L": (24, 0, 0), "DEF-thigh.R": (26, -6, 6), "DEF-shin.R": (36, 0, 0),
            }),
        ],
        # 3. BOSS_WIND_HEAVY — Towering overhead coil -> crushing cleave
        "boss_wind_heavy": [
            (0, {
                "DEF-hips": (-16, -24, 0), "DEF-spine.001": (-18, -18, 0), "DEF-spine.002": (-16, -14, 0), "DEF-head": (18, 24, 0),
                "DEF-upper_arm.R": (-148, 22, -16), "DEF-forearm.R": (-28, 42, 0), "DEF-hand.R": (-18, 0, 0),
                "DEF-upper_arm.L": (-138, -22, 18), "DEF-forearm.L": (-24, -36, 0),
                "DEF-thigh.L": (-32, 10, -8), "DEF-shin.L": (42, 0, 0), "DEF-thigh.R": (20, -10, 8), "DEF-shin.R": (32, 0, 0),
            }),
            (14, {
                "DEF-hips": (-20, -28, 0), "DEF-spine.001": (-22, -20, 0), "DEF-spine.002": (-18, -16, 0), "DEF-head": (22, 26, 0),
                "DEF-upper_arm.R": (-156, 26, -20), "DEF-forearm.R": (-32, 44, 0),
                "DEF-upper_arm.L": (-146, -26, 22), "DEF-forearm.L": (-28, -38, 0),
                "DEF-thigh.L": (-38, 10, -8), "DEF-shin.L": (52, 0, 0), "DEF-thigh.R": (24, -10, 8), "DEF-shin.R": (38, 0, 0),
            }),
            (21, {
                "DEF-hips": (38, 26, 0), "DEF-spine.001": (30, 18, 0), "DEF-spine.002": (24, 14, 0), "DEF-head": (-32, -20, 0),
                "DEF-upper_arm.R": (-36, 36, 18), "DEF-forearm.R": (10, 22, 0), "DEF-hand.R": (28, 0, 0),
                "DEF-upper_arm.L": (18, -24, -34), "DEF-forearm.L": (24, -30, 0),
                "DEF-thigh.L": (-52, 8, -8), "DEF-shin.L": (64, 0, 0), "DEF-thigh.R": (38, -8, 8), "DEF-shin.R": (34, 0, 0),
            }),
        ],
        # 4. BOSS_SLASH_SWEEP — Wide coiled horizontal execution arc
        "boss_slash_sweep": [
            (0, {
                "DEF-hips": (18, -58, 0), "DEF-spine.001": (14, -44, 0), "DEF-spine.002": (10, -34, 0), "DEF-head": (-14, 72, 0),
                "DEF-upper_arm.R": (12, -88, 36), "DEF-forearm.R": (18, 24, 0),
                "DEF-upper_arm.L": (20, 32, -34), "DEF-forearm.L": (26, -42, 0),
                "DEF-thigh.L": (-36, 10, -10), "DEF-shin.L": (46, 0, 0), "DEF-thigh.R": (24, -10, 10), "DEF-shin.R": (32, 0, 0),
            }),
            (12, {
                "DEF-hips": (22, 54, -8), "DEF-spine.001": (16, 46, -6), "DEF-spine.002": (10, 38, -4), "DEF-head": (-14, -66, 4),
                "DEF-upper_arm.R": (-16, 114, -24), "DEF-forearm.R": (-4, 14, 0),
                "DEF-upper_arm.L": (22, -62, -52), "DEF-forearm.L": (22, -46, 0),
                "DEF-thigh.L": (-42, 8, -8), "DEF-shin.L": (52, 0, 0), "DEF-thigh.R": (30, -8, 8), "DEF-shin.R": (26, 0, 0),
            }),
            (22, {
                "DEF-hips": (16, 62, -4), "DEF-spine.001": (12, 48, -3), "DEF-spine.002": (8, 40, 0), "DEF-head": (-10, -70, 2),
                "DEF-upper_arm.R": (-12, 122, -20), "DEF-forearm.R": (0, 12, 0),
                "DEF-upper_arm.L": (18, -58, -48), "DEF-forearm.L": (18, -40, 0),
                "DEF-thigh.L": (-32, 8, -8), "DEF-shin.L": (40, 0, 0), "DEF-thigh.R": (22, -8, 8), "DEF-shin.R": (22, 0, 0),
            }),
        ],
        # 5. BOSS_LANCE_RUSH — Low forward-driving lethal thrust
        "boss_lance_rush": [
            (0, {
                "DEF-hips": (32, -32, 0), "DEF-spine.001": (24, -22, 0), "DEF-spine.002": (18, -16, 0), "DEF-head": (-36, 48, 0),
                "DEF-upper_arm.R": (44, -48, 52), "DEF-forearm.R": (24, 58, 0),
                "DEF-upper_arm.L": (-24, 42, -30), "DEF-forearm.L": (18, -38, 0),
                "DEF-thigh.L": (-48, 8, -8), "DEF-shin.L": (62, 0, 0), "DEF-thigh.R": (40, -8, 8), "DEF-shin.R": (42, 0, 0),
            }),
            (10, {
                "DEF-hips": (34, 34, 6), "DEF-spine.001": (26, 26, 4), "DEF-spine.002": (18, 18, 2), "DEF-head": (-34, -44, 0),
                "DEF-upper_arm.R": (-86, 12, -4), "DEF-forearm.R": (4, 6, 0), "DEF-hand.R": (-24, 0, -8),
                "DEF-upper_arm.L": (48, -56, -62), "DEF-forearm.L": (24, -42, 0),
                "DEF-thigh.L": (42, 6, -6), "DEF-shin.L": (24, 0, 0), "DEF-thigh.R": (-56, -6, 6), "DEF-shin.R": (60, 0, 0),
            }),
            (20, {
                "DEF-hips": (28, 30, 4), "DEF-spine.001": (20, 22, 2), "DEF-spine.002": (14, 14, 0), "DEF-head": (-26, -38, 0),
                "DEF-upper_arm.R": (-80, 14, -6), "DEF-forearm.R": (8, 10, 0),
                "DEF-upper_arm.L": (40, -48, -56), "DEF-forearm.L": (20, -36, 0),
                "DEF-thigh.L": (34, 6, -6), "DEF-shin.L": (20, 0, 0), "DEF-thigh.R": (-46, -6, 6), "DEF-shin.R": (50, 0, 0),
            }),
        ],
        # 6. BOSS_STAGGER — Posture broken recoil, slumped heavy breathing
        "boss_stagger": [
            (0, {
                "DEF-hips": (-26, 18, 8), "DEF-spine.001": (-20, 14, 6), "DEF-spine.002": (-14, 10, 4), "DEF-head": (-28, -18, 6),
                "DEF-upper_arm.R": (-46, -54, 48), "DEF-forearm.R": (32, 36, 0),
                "DEF-upper_arm.L": (-42, 48, -46), "DEF-forearm.L": (34, -36, 0),
                "DEF-thigh.L": (-46, 10, -10), "DEF-shin.L": (68, 0, 0), "DEF-thigh.R": (-16, -10, 10), "DEF-shin.R": (52, 0, 0),
            }),
            (18, {
                "DEF-hips": (28, 10, 4), "DEF-spine.001": (24, 6, 4), "DEF-spine.002": (18, 4, 2), "DEF-head": (22, -8, 0),
                "DEF-upper_arm.R": (26, -34, 34), "DEF-forearm.R": (36, 28, 0),
                "DEF-upper_arm.L": (22, 32, -32), "DEF-forearm.L": (38, -28, 0),
                "DEF-thigh.L": (-54, 8, -10), "DEF-shin.L": (78, 0, 0), "DEF-thigh.R": (-28, -8, 10), "DEF-shin.R": (64, 0, 0),
            }),
            (36, {
                "DEF-hips": (22, 8, 2), "DEF-spine.001": (18, 4, 2), "DEF-spine.002": (14, 2, 0), "DEF-head": (16, -4, 0),
                "DEF-upper_arm.R": (24, -30, 30), "DEF-forearm.R": (32, 24, 0),
                "DEF-upper_arm.L": (20, 28, -28), "DEF-forearm.L": (34, -24, 0),
                "DEF-thigh.L": (-48, 8, -10), "DEF-shin.L": (70, 0, 0), "DEF-thigh.R": (-24, -8, 10), "DEF-shin.R": (56, 0, 0),
            }),
        ],
        # 7. BOSS_PHASE2_ROAR — Dramatic chest-out skyward roar with arms flung wide
        "boss_phase2_roar": [
            (0, {
                "DEF-hips": (24, 0, 0), "DEF-spine.001": (22, 0, 0), "DEF-spine.002": (16, 0, 0), "DEF-head": (18, 0, 0),
                "DEF-upper_arm.R": (38, 44, -28), "DEF-forearm.R": (34, 48, 0),
                "DEF-upper_arm.L": (38, -44, 28), "DEF-forearm.L": (34, -48, 0),
                "DEF-thigh.L": (-44, 10, -10), "DEF-shin.L": (62, 0, 0), "DEF-thigh.R": (-24, -10, 10), "DEF-shin.R": (46, 0, 0),
            }),
            (14, {
                "DEF-hips": (-24, 0, 0), "DEF-spine.001": (-28, 0, 0), "DEF-spine.002": (-24, 0, 0), "DEF-head": (-38, 0, 0),
                "DEF-upper_arm.R": (-42, -78, 56), "DEF-forearm.R": (-24, 34, 0),
                "DEF-upper_arm.L": (-42, 78, -56), "DEF-forearm.L": (-24, -34, 0),
                "DEF-thigh.L": (-26, 12, -12), "DEF-shin.L": (36, 0, 0), "DEF-thigh.R": (16, -12, 12), "DEF-shin.R": (26, 0, 0),
            }),
            (32, {
                "DEF-hips": (-18, 0, 0), "DEF-spine.001": (-20, 0, 0), "DEF-spine.002": (-16, 0, 0), "DEF-head": (-28, 0, 0),
                "DEF-upper_arm.R": (-34, -72, 48), "DEF-forearm.R": (-18, 28, 0),
                "DEF-upper_arm.L": (-34, 72, -48), "DEF-forearm.L": (-18, -28, 0),
                "DEF-thigh.L": (-24, 12, -12), "DEF-shin.L": (32, 0, 0), "DEF-thigh.R": (14, -12, 12), "DEF-shin.R": (22, 0, 0),
            }),
        ],
        # 8. BOSS_DEFEAT — Fall heavily to one knee, bowed head
        "boss_defeat": [
            (0, {
                "DEF-hips": (18, 0, 0), "DEF-spine.001": (16, 0, 0), "DEF-spine.002": (12, 0, 0), "DEF-head": (12, 0, 0),
                "DEF-upper_arm.R": (26, -32, 32), "DEF-forearm.R": (32, 24, 0),
                "DEF-upper_arm.L": (22, 28, -28), "DEF-forearm.L": (28, -24, 0),
                "DEF-thigh.L": (-52, 8, -8), "DEF-shin.L": (76, 0, 0), "DEF-thigh.R": (22, -8, 8), "DEF-shin.R": (66, 0, 0),
            }),
            (24, {
                "DEF-hips": (38, 0, 4), "DEF-spine.001": (34, 0, 2), "DEF-spine.002": (28, 0, 0), "DEF-head": (42, 0, 0),
                "DEF-upper_arm.R": (46, -24, 38), "DEF-forearm.R": (42, 16, 0),
                "DEF-upper_arm.L": (42, 22, -36), "DEF-forearm.L": (44, -16, 0),
                "DEF-thigh.L": (-78, 8, -8), "DEF-shin.L": (106, 0, 0), "DEF-thigh.R": (42, -8, 8), "DEF-shin.R": (98, 0, 0),
            }),
        ],
    }

    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")

    for name, keys in CLIPS.items():
        act = bpy.data.actions.new(name=name)
        arm.animation_data.action = act
        for pb in arm.pose.bones:
            pb.rotation_mode = "QUATERNION"
            pb.rotation_quaternion = Quaternion((1, 0, 0, 0))
            pb.location = Vector((0, 0, 0))
        for fr, pose_d in keys:
            bpy.context.scene.frame_set(fr)
            for bname, (rx, ry, rz) in pose_d.items():
                pb = arm.pose.bones.get(bname)
                if pb:
                    set_char_rot(pb, rx, ry, rz)
                    pb.keyframe_insert(data_path="rotation_quaternion", frame=fr)
        for fc in act.fcurves:
            for kp in fc.keyframe_points:
                kp.interpolation = "BEZIER"
                kp.handle_left_type = "AUTO_CLAMPED"
                kp.handle_right_type = "AUTO_CLAMPED"
        track = arm.animation_data.nla_tracks.new()
        track.name = name
        strip = track.strips.new(name, 0, act)
        strip.name = name
        arm.animation_data.action = None

    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(
        filepath=OUT_PACK,
        export_format="GLB",
        export_yup=True,
        export_apply=False,
        export_skins=True,
        export_def_bones=False,
        export_animations=True,
        export_nla_strips=True,
        export_nla_strips_merged_animation_name="",
        export_force_sampling=True,
        export_optimize_animation_size=True,
    )
    h = hashlib.sha256(open(OUT_PACK, "rb").read()).hexdigest()
    print(f"EXPORTED {os.path.basename(OUT_PACK)} ({os.path.getsize(OUT_PACK)} B, {len(CLIPS)} clips) SHA256={h}")


if __name__ == "__main__":
    bake_boss_arts()
    print("WAVE_8C1_BOSS_ANIMS_DONE")
