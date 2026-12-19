"""
Wave-7D-1 — 8 Distinct 3-Beat Anime Skill Cast Animations (Blender 4.3.2)
Bakes 8 unmistakable martial/arcane skill animations onto UAL1 Rigify armature
and exports: custom_assets/animations/eclipse_skill_arts.glb

Every clip features crisp 3-beat anime staging (Anticipation -> Snap Release -> Follow-Through):
  1. skill_wave   : Deep Iaijutsu draw-slash sweeping 210 deg horizontal blade wave
  2. skill_blink  : Low crouched lightning-step dash-piercer thrust
  3. skill_spin   : Full-torso soaring cyclone whirl cut
  4. skill_slam   : Two-handed sky-vault overhead meteor ground slam
  5. skill_summon : Regal sky-pointing sword invocation -> downward command drop
  6. skill_flurry : Rapid 3-angle cross-cut omnislash flurry
  7. skill_beam   : Coiled rib-charge -> explosive open-palm / Haki shockwave release
  8. skill_dragon : Sweeping twin-arm spirit-dragon unleash & soaring posture

100% original procedural keyframe animation (CC0 / Project Original).
"""
import bpy
import hashlib
import math
import os
from mathutils import Quaternion, Vector

ROOT = r"d:\GITHUB\EclipseAscension\custom_assets\animations"
SRC_RIG = os.path.join(ROOT, "quaternius_ual1_cc0.glb")
OUT_PACK = os.path.join(ROOT, "eclipse_skill_arts.glb")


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


def bake_skill_arts():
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
        # 1. SKILL_WAVE — Deep Iaijutsu Coiled Draw -> Explosive 210° Horizontal Wave Sweep!
        "skill_wave": [
            (0, {
                "DEF-hips": (24, -48, 0), "DEF-spine.001": (16, -34, 0), "DEF-spine.002": (10, -28, 0), "DEF-head": (-18, 72, 0),
                "DEF-upper_arm.R": (28, -58, 42), "DEF-forearm.R": (24, 86, 12), "DEF-hand.R": (0, 20, -16),
                "DEF-upper_arm.L": (24, -46, -42), "DEF-forearm.L": (26, -74, 0),
                "DEF-thigh.L": (-42, 12, -10), "DEF-shin.L": (54, 0, 0), "DEF-thigh.R": (32, -14, 12), "DEF-shin.R": (38, 0, 0),
            }),
            (6, {
                "DEF-hips": (18, 46, -8), "DEF-spine.001": (12, 38, -6), "DEF-spine.002": (8, 34, -4), "DEF-head": (-12, -62, 6),
                "DEF-upper_arm.R": (-16, 108, -28), "DEF-forearm.R": (-6, 18, 0), "DEF-hand.R": (-12, -16, 18),
                "DEF-upper_arm.L": (18, -68, -62), "DEF-forearm.L": (22, -48, 0),
                "DEF-thigh.L": (-28, 8, -8), "DEF-shin.L": (34, 0, 0), "DEF-thigh.R": (26, -12, 8), "DEF-shin.R": (24, 0, 0),
            }),
            (16, {
                "DEF-hips": (12, 56, -4), "DEF-spine.001": (8, 42, -3), "DEF-spine.002": (4, 36, 0), "DEF-head": (-8, -68, 4),
                "DEF-upper_arm.R": (-10, 118, -22), "DEF-forearm.R": (0, 12, 0),
                "DEF-upper_arm.L": (14, -62, -58), "DEF-forearm.L": (18, -42, 0),
                "DEF-thigh.L": (-22, 6, -6), "DEF-shin.L": (26, 0, 0), "DEF-thigh.R": (20, -10, 6), "DEF-shin.R": (20, 0, 0),
            }),
        ],
        # 2. SKILL_BLINK — Sprinter Low Crouch -> Hyper-Extended Lightning Piercer Thrust!
        "skill_blink": [
            (0, {
                "DEF-hips": (34, 36, 0), "DEF-spine.001": (22, 24, 0), "DEF-spine.002": (16, 18, 0), "DEF-head": (-38, -54, 0),
                "DEF-upper_arm.R": (46, -44, 58), "DEF-forearm.R": (22, 54, 0),
                "DEF-upper_arm.L": (-26, 48, -32), "DEF-forearm.L": (18, -36, 0),
                "DEF-thigh.L": (-52, 8, -8), "DEF-shin.L": (64, 0, 0), "DEF-thigh.R": (44, -8, 8), "DEF-shin.R": (46, 0, 0),
            }),
            (5, {
                "DEF-hips": (28, -42, 6), "DEF-spine.001": (20, -32, 4), "DEF-spine.002": (14, -24, 4), "DEF-head": (-30, 56, 0),
                "DEF-upper_arm.R": (-82, 16, -6), "DEF-forearm.R": (4, 8, 0), "DEF-hand.R": (-28, 0, -12),
                "DEF-upper_arm.L": (42, -56, -64), "DEF-forearm.L": (24, -46, 0),
                "DEF-thigh.L": (36, 6, -6), "DEF-shin.L": (26, 0, 0), "DEF-thigh.R": (-54, -6, 6), "DEF-shin.R": (58, 0, 0),
            }),
            (15, {
                "DEF-hips": (22, -36, 4), "DEF-spine.001": (16, -28, 3), "DEF-spine.002": (10, -20, 2), "DEF-head": (-22, 48, 0),
                "DEF-upper_arm.R": (-76, 18, -8), "DEF-forearm.R": (8, 12, 0),
                "DEF-upper_arm.L": (36, -52, -58), "DEF-forearm.L": (20, -40, 0),
                "DEF-thigh.L": (28, 6, -6), "DEF-shin.L": (22, 0, 0), "DEF-thigh.R": (-44, -6, 6), "DEF-shin.R": (48, 0, 0),
            }),
        ],
        # 3. SKILL_SPIN — Coiled Hurricane Whirl Slash (Dramatic Torso Twist + Wide Horizontal Blade Arc!)
        "skill_spin": [
            (0, {
                "DEF-hips": (20, -56, -8), "DEF-spine.001": (14, -42, -6), "DEF-spine.002": (10, -36, -4), "DEF-head": (-16, 76, 0),
                "DEF-upper_arm.R": (-24, -64, 14), "DEF-forearm.R": (8, 24, 0),
                "DEF-upper_arm.L": (-18, 46, -18), "DEF-forearm.L": (12, -32, 0),
                "DEF-thigh.L": (-36, 10, -10), "DEF-shin.L": (48, 0, 0), "DEF-thigh.R": (26, -10, 10), "DEF-shin.R": (36, 0, 0),
            }),
            (6, {
                "DEF-hips": (14, 72, 12), "DEF-spine.001": (10, 56, 10), "DEF-spine.002": (6, 48, 8), "DEF-head": (-10, -72, 0),
                "DEF-upper_arm.R": (-12, 92, -36), "DEF-forearm.R": (0, 10, 0),
                "DEF-upper_arm.L": (-12, -92, 36), "DEF-forearm.L": (0, -10, 0),
                "DEF-thigh.L": (-44, 6, -12), "DEF-shin.L": (58, 0, 0), "DEF-thigh.R": (-24, -6, 12), "DEF-shin.R": (46, 0, 0),
            }),
            (13, {
                "DEF-hips": (18, -44, -6), "DEF-spine.001": (12, -32, -4), "DEF-spine.002": (8, -24, 0), "DEF-head": (-12, 58, 0),
                "DEF-upper_arm.R": (-8, 106, -24), "DEF-forearm.R": (6, 18, 0),
                "DEF-upper_arm.L": (16, -68, -56), "DEF-forearm.L": (18, -44, 0),
                "DEF-thigh.L": (-32, 8, -8), "DEF-shin.L": (38, 0, 0), "DEF-thigh.R": (22, -8, 8), "DEF-shin.R": (26, 0, 0),
            }),
        ],
        # 4. SKILL_SLAM — High Sky-Vault Two-Hand Overhead Windup -> Tectonic Ground-Crushing Slam!
        "skill_slam": [
            (0, {
                "DEF-hips": (-18, 0, 0), "DEF-spine.001": (-16, 0, 0), "DEF-spine.002": (-14, 0, 0), "DEF-head": (18, 0, 0),
                "DEF-upper_arm.R": (-146, 26, -18), "DEF-forearm.R": (-26, 38, 0),
                "DEF-upper_arm.L": (-142, -26, 18), "DEF-forearm.L": (-26, -38, 0),
                "DEF-thigh.L": (-48, 8, -8), "DEF-shin.L": (68, 0, 0), "DEF-thigh.R": (-28, -8, 8), "DEF-shin.R": (56, 0, 0),
            }),
            (7, {
                "DEF-hips": (38, 10, 0), "DEF-spine.001": (28, 8, 0), "DEF-spine.002": (22, 6, 0), "DEF-head": (-26, -12, 0),
                "DEF-upper_arm.R": (36, 44, 24), "DEF-forearm.R": (16, 26, 0), "DEF-hand.R": (24, 0, -12),
                "DEF-upper_arm.L": (34, -44, -24), "DEF-forearm.L": (16, -26, 0),
                "DEF-thigh.L": (-48, 10, -10), "DEF-shin.L": (58, 0, 0), "DEF-thigh.R": (36, -10, 10), "DEF-shin.R": (46, 0, 0),
            }),
            (18, {
                "DEF-hips": (32, 8, 0), "DEF-spine.001": (22, 6, 0), "DEF-spine.002": (18, 4, 0), "DEF-head": (-22, -10, 0),
                "DEF-upper_arm.R": (32, 42, 26), "DEF-forearm.R": (18, 28, 0),
                "DEF-upper_arm.L": (30, -42, -26), "DEF-forearm.L": (18, -28, 0),
                "DEF-thigh.L": (-42, 8, -10), "DEF-shin.L": (52, 0, 0), "DEF-thigh.R": (32, -8, 10), "DEF-shin.R": (40, 0, 0),
            }),
        ],
        # 5. SKILL_SUMMON — Regal Sky-Pointing Blade Invocation -> Crisp Command Drop!
        "skill_summon": [
            (0, {
                "DEF-hips": (-4, -18, 0), "DEF-spine.001": (-6, -12, 0), "DEF-spine.002": (-6, -10, 0), "DEF-head": (-14, 28, 0),
                "DEF-upper_arm.R": (-142, 16, -24), "DEF-forearm.R": (-14, 16, 0), "DEF-hand.R": (-12, 0, 0),
                "DEF-upper_arm.L": (16, -54, -44), "DEF-forearm.L": (24, -84, 0),
                "DEF-thigh.L": (-16, 6, -6), "DEF-shin.L": (20, 0, 0), "DEF-thigh.R": (14, -6, 6), "DEF-shin.R": (16, 0, 0),
            }),
            (8, {
                "DEF-hips": (14, 22, 0), "DEF-spine.001": (10, 16, 0), "DEF-spine.002": (8, 14, 0), "DEF-head": (-12, -26, 0),
                "DEF-upper_arm.R": (-42, 28, -18), "DEF-forearm.R": (-8, 12, 0),
                "DEF-upper_arm.L": (-58, -18, 16), "DEF-forearm.L": (6, -12, 0),
                "DEF-thigh.L": (-26, 6, -6), "DEF-shin.L": (32, 0, 0), "DEF-thigh.R": (22, -6, 6), "DEF-shin.R": (22, 0, 0),
            }),
            (18, {
                "DEF-hips": (10, 18, 0), "DEF-spine.001": (8, 14, 0), "DEF-spine.002": (6, 10, 0), "DEF-head": (-10, -22, 0),
                "DEF-upper_arm.R": (-34, 24, -16), "DEF-forearm.R": (-4, 14, 0),
                "DEF-upper_arm.L": (-48, -16, 14), "DEF-forearm.L": (10, -16, 0),
                "DEF-thigh.L": (-22, 6, -6), "DEF-shin.L": (26, 0, 0), "DEF-thigh.R": (18, -6, 6), "DEF-shin.R": (18, 0, 0),
            }),
        ],
        # 6. SKILL_FLURRY — 3-Hit High-Speed Cross-Cut Omnislash Barrage!
        "skill_flurry": [
            (0, {
                "DEF-hips": (22, -38, 6), "DEF-spine.001": (16, -28, 4), "DEF-spine.002": (10, -24, 0), "DEF-head": (-18, 52, 0),
                "DEF-upper_arm.R": (-48, 72, -28), "DEF-forearm.R": (12, 34, 0),
                "DEF-upper_arm.L": (24, -52, -46), "DEF-forearm.L": (22, -62, 0),
                "DEF-thigh.L": (-36, 8, -8), "DEF-shin.L": (42, 0, 0), "DEF-thigh.R": (28, -8, 8), "DEF-shin.R": (30, 0, 0),
            }),
            (4, {
                "DEF-hips": (22, 44, -8), "DEF-spine.001": (16, 36, -6), "DEF-spine.002": (10, 30, 0), "DEF-head": (-18, -56, 0),
                "DEF-upper_arm.R": (22, 86, 18), "DEF-forearm.R": (14, 28, 0),
                "DEF-upper_arm.L": (-46, -68, 28), "DEF-forearm.L": (12, -32, 0),
                "DEF-thigh.L": (-30, 8, -8), "DEF-shin.L": (36, 0, 0), "DEF-thigh.R": (24, -8, 8), "DEF-shin.R": (26, 0, 0),
            }),
            (9, {
                "DEF-hips": (24, -46, 8), "DEF-spine.001": (18, -36, 6), "DEF-spine.002": (12, -30, 0), "DEF-head": (-20, 58, 0),
                "DEF-upper_arm.R": (-68, -24, -18), "DEF-forearm.R": (6, 22, 0),
                "DEF-upper_arm.L": (24, -76, -42), "DEF-forearm.L": (16, -44, 0),
                "DEF-thigh.L": (-40, 8, -8), "DEF-shin.L": (48, 0, 0), "DEF-thigh.R": (32, -8, 8), "DEF-shin.R": (34, 0, 0),
            }),
            (15, {
                "DEF-hips": (18, 48, -6), "DEF-spine.001": (14, 36, -4), "DEF-spine.002": (8, 30, 0), "DEF-head": (-14, -56, 0),
                "DEF-upper_arm.R": (-16, 112, -26), "DEF-forearm.R": (0, 14, 0),
                "DEF-upper_arm.L": (-16, -104, 26), "DEF-forearm.L": (0, -14, 0),
                "DEF-thigh.L": (-34, 8, -8), "DEF-shin.L": (40, 0, 0), "DEF-thigh.R": (26, -8, 8), "DEF-shin.R": (28, 0, 0),
            }),
        ],
        # 7. SKILL_BEAM — Coiled Energy Charge -> Explosive Two-Hand Haki / Singularity Release!
        "skill_beam": [
            (0, {
                "DEF-hips": (18, 0, 0), "DEF-spine.001": (16, 0, 0), "DEF-spine.002": (14, 0, 0), "DEF-head": (-18, 0, 0),
                "DEF-upper_arm.R": (24, 52, 42), "DEF-forearm.R": (28, 92, 0),
                "DEF-upper_arm.L": (24, -52, -42), "DEF-forearm.L": (28, -92, 0),
                "DEF-thigh.L": (-32, 12, -12), "DEF-shin.L": (44, 0, 0), "DEF-thigh.R": (-32, -12, 12), "DEF-shin.R": (44, 0, 0),
            }),
            (7, {
                "DEF-hips": (-10, 0, 0), "DEF-spine.001": (-12, 0, 0), "DEF-spine.002": (-10, 0, 0), "DEF-head": (12, 0, 0),
                "DEF-upper_arm.R": (-78, -28, -26), "DEF-forearm.R": (6, 14, 0),
                "DEF-upper_arm.L": (-78, 28, 26), "DEF-forearm.L": (6, -14, 0),
                "DEF-thigh.L": (-24, 14, -14), "DEF-shin.L": (32, 0, 0), "DEF-thigh.R": (26, -14, 14), "DEF-shin.R": (26, 0, 0),
            }),
            (18, {
                "DEF-hips": (-6, 0, 0), "DEF-spine.001": (-8, 0, 0), "DEF-spine.002": (-6, 0, 0), "DEF-head": (8, 0, 0),
                "DEF-upper_arm.R": (-68, -24, -22), "DEF-forearm.R": (10, 18, 0),
                "DEF-upper_arm.L": (-68, 24, 22), "DEF-forearm.L": (10, -18, 0),
                "DEF-thigh.L": (-20, 12, -12), "DEF-shin.L": (26, 0, 0), "DEF-thigh.R": (20, -12, 12), "DEF-shin.R": (22, 0, 0),
            }),
        ],
        # 8. SKILL_DRAGON — Soaring Arms-Wide Spirit Invocation -> Forward Dragon Unleash!
        "skill_dragon": [
            (0, {
                "DEF-hips": (-12, 0, 0), "DEF-spine.001": (-14, 0, 0), "DEF-spine.002": (-12, 0, 0), "DEF-head": (-16, 0, 0),
                "DEF-upper_arm.R": (-28, -56, -42), "DEF-forearm.R": (-12, 24, 0),
                "DEF-upper_arm.L": (-28, 56, 42), "DEF-forearm.L": (-12, -24, 0),
                "DEF-thigh.L": (-22, 8, -10), "DEF-shin.L": (32, 0, 0), "DEF-thigh.R": (16, -8, 10), "DEF-shin.R": (26, 0, 0),
            }),
            (7, {
                "DEF-hips": (20, 18, 0), "DEF-spine.001": (16, 14, 0), "DEF-spine.002": (12, 12, 0), "DEF-head": (-16, -18, 0),
                "DEF-upper_arm.R": (-88, 24, -12), "DEF-forearm.R": (8, 16, 0),
                "DEF-upper_arm.L": (-76, -18, 14), "DEF-forearm.L": (10, -18, 0),
                "DEF-thigh.L": (-36, 8, -8), "DEF-shin.L": (42, 0, 0), "DEF-thigh.R": (32, -8, 8), "DEF-shin.R": (30, 0, 0),
            }),
            (18, {
                "DEF-hips": (14, 14, 0), "DEF-spine.001": (10, 10, 0), "DEF-spine.002": (8, 8, 0), "DEF-head": (-12, -14, 0),
                "DEF-upper_arm.R": (-78, 20, -14), "DEF-forearm.R": (10, 18, 0),
                "DEF-upper_arm.L": (-66, -14, 16), "DEF-forearm.L": (12, -20, 0),
                "DEF-thigh.L": (-28, 6, -6), "DEF-shin.L": (34, 0, 0), "DEF-thigh.R": (26, -6, 6), "DEF-shin.R": (24, 0, 0),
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
    bake_skill_arts()
    print("WAVE_7D1_SKILL_ANIMS_DONE")
