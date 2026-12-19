"""
Wave-7A — Athletic 8-Way Anime Combat Locomotion Pack (Blender 4.3.2)
Bakes 6 crisp, loop-seamless combat locomotion clips onto UAL1 Rigify armature
and exports: custom_assets/animations/eclipse_locomotion.glb

Eliminates the awkward unarmed Sprint_Loop arm flailing & sideways skating:
  - run_fwd     : Sleek anime swordsman forward run (weapon trailed cleanly at hip!)
  - run_back    : Agile locked-on combat backpedal (weapon held in guard!)
  - strafe_l    : Locked-on lateral strafe left (clean side-step footwork, torso facing boss!)
  - strafe_r    : Locked-on lateral strafe right (mirrored side-step footwork!)
  - jog_combat  : Poised mid-speed anime combat jog (graceful stride, upright posture!)
  - w2_run_fwd  : Heavy Greatsword / Scythe over-shoulder combat sprint!

100% original procedural keyframe animation (CC0 / Project Original).
"""
import bpy
import hashlib
import math
import os
from mathutils import Quaternion, Vector

ROOT = r"d:\GITHUB\EclipseAscension\custom_assets\animations"
SRC_RIG = os.path.join(ROOT, "quaternius_ual1_cc0.glb")
OUT_PACK = os.path.join(ROOT, "eclipse_locomotion.glb")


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


def sample_run_fwd(u, heavy_weapon=False, jog=False):
    """Smooth sinusoidal athletic anime run cycle u in [0, 1]."""
    th = u * math.tau
    s = math.sin(th)
    c = math.cos(th)
    s2 = math.sin(th * 2.0)

    amp = 0.72 if jog else 1.0
    lean = 8.0 if jog else (13.0 if not heavy_weapon else 15.0)
    # Thighs: negative X = leg swings forward in Blender Z-up -> Godot -Z forward!
    # Wait: check build_wave6b_weapon_anims.py convention:
    # DEF-thigh.L (-30, 0, 0) = forward leg lunge; DEF-shin.L (+36, 0, 0) = knee bends backward!
    tl = -8.0 - 36.0 * amp * s
    tr = -8.0 + 36.0 * amp * s
    # Natural knee bend: kicks up cleanly during swing recovery, slightly flexed at plant
    sl = 16.0 + 48.0 * amp * max(0.0, c) + 12.0 * amp * max(0.0, s)
    sr = 16.0 + 48.0 * amp * max(0.0, -c) + 12.0 * amp * max(0.0, -s)
    fl = -12.0 * amp * s - 14.0 * amp * max(0.0, c)
    fr = 12.0 * amp * s - 14.0 * amp * max(0.0, -c)

    pose = {
        "DEF-hips": (lean * 0.45 + 2.0 * s2, 7.5 * amp * s, -3.5 * amp * s),
        "DEF-spine.001": (lean * 0.35, -6.5 * amp * s, 2.0 * amp * s),
        "DEF-spine.002": (lean * 0.25, -6.5 * amp * s, 1.5 * amp * s),
        "DEF-head": (-lean * 0.85, 5.0 * amp * s, 0.0),
        "DEF-thigh.L": (tl, 3.0, -3.0),
        "DEF-shin.L": (sl, 0.0, 0.0),
        "DEF-foot.L": (fl, 0.0, 0.0),
        "DEF-thigh.R": (tr, -3.0, 3.0),
        "DEF-shin.R": (sr, 0.0, 0.0),
        "DEF-foot.R": (fr, 0.0, 0.0),
    }
    if heavy_weapon:
        # Greatsword / Scythe carried diagonally behind right shoulder/back (zero thigh clipping!)
        pose["DEF-upper_arm.R"] = (-26.0 + 5.0 * s, -28.0, 48.0)
        pose["DEF-forearm.R"] = (-18.0, 62.0, 12.0)
        pose["DEF-hand.R"] = (8.0, 10.0, -14.0)
        pose["DEF-upper_arm.L"] = (14.0 + 20.0 * amp * s, -16.0, -56.0)
        pose["DEF-forearm.L"] = (18.0 + 12.0 * max(0.0, s), -46.0, 0.0)
    else:
        # Katana / Sword trailed sleekly back-right (anime swordsman run!) while left arm counter-swings naturally
        pose["DEF-upper_arm.R"] = (22.0 + 7.0 * s, -22.0, 56.0)
        pose["DEF-forearm.R"] = (12.0 - 6.0 * s, 28.0, 10.0)
        pose["DEF-hand.R"] = (14.0, -12.0, -16.0)
        pose["DEF-upper_arm.L"] = (8.0 + 26.0 * amp * s, -10.0, -58.0)
        pose["DEF-forearm.L"] = (22.0 + 18.0 * amp * max(0.0, s), -42.0, -6.0)
    return pose


def sample_run_back(u):
    """Agile locked-on combat backpedal: eyes & weapon forward, crisp backward steps."""
    th = u * math.tau
    s = math.sin(th)
    c = math.cos(th)
    tl = -12.0 + 28.0 * s
    tr = -12.0 - 28.0 * s
    sl = 22.0 + 36.0 * max(0.0, -c)
    sr = 22.0 + 36.0 * max(0.0, c)
    return {
        "DEF-hips": (10.0, -8.0 * s, 2.5 * s),
        "DEF-spine.001": (6.0, 6.0 * s, 0.0),
        "DEF-spine.002": (4.0, 4.0 * s, 0.0),
        "DEF-head": (-14.0, -2.0 * s, 0.0),
        "DEF-upper_arm.R": (16.0, 34.0, 48.0),
        "DEF-forearm.R": (22.0, 58.0, 12.0),
        "DEF-hand.R": (4.0, 8.0, -8.0),
        "DEF-upper_arm.L": (14.0, -34.0, -48.0),
        "DEF-forearm.L": (24.0, -54.0, -10.0),
        "DEF-thigh.L": (tl, 5.0, -5.0),
        "DEF-shin.L": (sl, 0.0, 0.0),
        "DEF-foot.L": (8.0 * s, 0.0, 0.0),
        "DEF-thigh.R": (tr, -5.0, 5.0),
        "DEF-shin.R": (sr, 0.0, 0.0),
        "DEF-foot.R": (-8.0 * s, 0.0, 0.0),
    }


def sample_strafe(u, dir_sign):
    """Locked-on lateral strafe (dir_sign = +1 right, -1 left): clean side-gliding combat footwork."""
    th = u * math.tau
    s = math.sin(th)
    c = math.cos(th)
    bank = 7.0 * dir_sign
    # Lead leg reaches laterally, trail leg pushes & crosses slightly with soft knee flex
    roll_l = -10.0 - 16.0 * s * dir_sign
    roll_r = 10.0 + 16.0 * s * dir_sign
    pitch_l = -14.0 - 14.0 * c
    pitch_r = -14.0 + 14.0 * c
    sl = 24.0 + 26.0 * max(0.0, c)
    sr = 24.0 + 26.0 * max(0.0, -c)
    return {
        "DEF-hips": (10.0, -10.0 * dir_sign + 5.0 * s, bank),
        "DEF-spine.001": (6.0, 6.0 * dir_sign - 3.0 * s, -bank * 0.5),
        "DEF-spine.002": (4.0, 6.0 * dir_sign, -bank * 0.4),
        "DEF-head": (-14.0, -4.0 * dir_sign, 0.0),
        "DEF-upper_arm.R": (18.0 + 4.0 * s, 24.0, 52.0),
        "DEF-forearm.R": (18.0, 48.0, 10.0),
        "DEF-hand.R": (8.0, 0.0, -12.0),
        "DEF-upper_arm.L": (14.0 - 4.0 * s, -28.0, -52.0),
        "DEF-forearm.L": (24.0, -52.0, -8.0),
        "DEF-thigh.L": (pitch_l, 6.0, roll_l),
        "DEF-shin.L": (sl, 0.0, 0.0),
        "DEF-foot.L": (-8.0 * max(0.0, c), 0.0, -roll_l * 0.45),
        "DEF-thigh.R": (pitch_r, -6.0, roll_r),
        "DEF-shin.R": (sr, 0.0, 0.0),
        "DEF-foot.R": (-8.0 * max(0.0, -c), 0.0, -roll_r * 0.45),
    }


def bake_locomotion():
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

    clips = [
        ("run_fwd", 20, lambda u: sample_run_fwd(u, heavy_weapon=False, jog=False)),
        ("jog_combat", 24, lambda u: sample_run_fwd(u, heavy_weapon=False, jog=True)),
        ("w2_run_fwd", 22, lambda u: sample_run_fwd(u, heavy_weapon=True, jog=False)),
        ("run_back", 22, sample_run_back),
        ("strafe_l", 20, lambda u: sample_strafe(u, -1.0)),
        ("strafe_r", 20, lambda u: sample_strafe(u, 1.0)),
    ]

    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")

    for name, n_frames, fn in clips:
        act = bpy.data.actions.new(name=name)
        arm.animation_data.action = act
        for pb in arm.pose.bones:
            pb.rotation_mode = "QUATERNION"
            pb.rotation_quaternion = Quaternion((1, 0, 0, 0))
            pb.location = Vector((0, 0, 0))
        # Keyframe every 2 frames + exact wrap frame == frame 0 for zero-pop seamless looping!
        step_frames = list(range(0, n_frames, 2)) + [n_frames]
        for fr in step_frames:
            u = 0.0 if fr == n_frames else (float(fr) / float(n_frames))
            bpy.context.scene.frame_set(fr)
            pose_d = fn(u)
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
    print(f"EXPORTED {os.path.basename(OUT_PACK)} ({os.path.getsize(OUT_PACK)} B, {len(clips)} clips) SHA256={h}")


if __name__ == "__main__":
    bake_locomotion()
    print("WAVE_7A_LOCOMOTION_DONE")
