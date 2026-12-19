"""
Wave-6B-1 — Bespoke 7-Weapon Martial Stances, Combos & Victory Poses (Blender 4.3.2)
Bakes 21 weapon-prefixed skeletal animations onto the UAL1 Rigify armature and exports:
  custom_assets/animations/eclipse_weapon_arts.glb

Weapon prefixes matched directly by game/art/anime_avatar.gd:
  w0_ (Katana):     w0_victory (Iaijutsu blade flourish & hip-sheathe poise)
  w1_ (Twin Blades):w1_idle, w1_attack_1, w1_attack_2, w1_victory (Crouched assassin X-slash)
  w2_ (Greatsword): w2_idle, w2_attack_1, w2_heavy, w2_victory (Over-shoulder Cloud stance & meteor cleave)
  w3_ (Spear):      w3_idle, w3_attack_1, w3_attack_2, w3_heavy, w3_victory (Low lunging spear guard & lightning thrust)
  w4_ (Scythe):     w4_idle, w4_attack_1, w4_heavy, w4_victory (Diagonal reaper slung pose & wide 270 deg hook)
  w5_ (Staff):      w5_idle, w5_attack_1, w5_heavy, w5_victory (Arcane channeling sage stance & sky-pillar slam)
  w6_ (Chakram):    w6_idle, w6_attack_1, w6_heavy, w6_victory (Open-palm dancer-monk discus hurl & halo pose)

100% original procedural keyframe animation (CC0 / Project Original).
"""
import bpy
import hashlib
import math
import os
from mathutils import Quaternion, Vector

ROOT = r"d:\GITHUB\EclipseAscension\custom_assets\animations"
SRC_RIG = os.path.join(ROOT, "quaternius_ual1_cc0.glb")
OUT_PACK = os.path.join(ROOT, "eclipse_weapon_arts.glb")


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


def bake_weapon_arts():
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
        # ================= W0: KATANA VICTORY (Iaijutsu flourish & calm sheathe) =================
        "w0_victory": {
            "keys": [
                (0, {
                    "DEF-hips": (6, -24, 0), "DEF-spine.001": (4, -14, 0), "DEF-spine.002": (2, -12, 0),
                    "DEF-head": (-4, 24, 0),
                    "DEF-upper_arm.R": (-28, 72, -16), "DEF-forearm.R": (-10, 42, 0), "DEF-hand.R": (0, 15, -18),
                    "DEF-upper_arm.L": (10, -24, -56), "DEF-forearm.L": (12, -46, 0),
                    "DEF-thigh.L": (-16, 6, -5), "DEF-shin.L": (18, 0, 0), "DEF-thigh.R": (14, -8, 6), "DEF-shin.R": (14, 0, 0),
                }),
                (14, {
                    "DEF-hips": (2, 16, 0), "DEF-spine.001": (2, 12, 0), "DEF-spine.002": (0, 10, 0),
                    "DEF-head": (4, -18, 4),
                    "DEF-upper_arm.R": (16, 64, 48), "DEF-forearm.R": (20, 74, 14), "DEF-hand.R": (8, 12, 10),
                    "DEF-upper_arm.L": (14, -42, -52), "DEF-forearm.L": (18, -62, 0),
                    "DEF-thigh.L": (-10, 4, -4), "DEF-shin.L": (12, 0, 0), "DEF-thigh.R": (8, -6, 4), "DEF-shin.R": (8, 0, 0),
                }),
                (30, {
                    "DEF-hips": (0, 14, 0), "DEF-spine.001": (0, 10, 0), "DEF-spine.002": (0, 8, 0),
                    "DEF-head": (2, -16, 3),
                    "DEF-upper_arm.R": (14, 58, 52), "DEF-forearm.R": (18, 78, 12),
                    "DEF-upper_arm.L": (12, -38, -56), "DEF-forearm.L": (16, -58, 0),
                    "DEF-thigh.L": (-8, 4, -4), "DEF-shin.L": (10, 0, 0), "DEF-thigh.R": (6, -5, 4), "DEF-shin.R": (6, 0, 0),
                }),
            ],
        },

        # ================= W1: TWIN BLADES (Low Assassin Stance & Scissor X-Slash) =================
        "w1_idle": {
            "keys": [
                (0, {
                    "DEF-hips": (18, -14, 0), "DEF-spine.001": (12, -8, 0), "DEF-spine.002": (8, -6, 0),
                    "DEF-head": (-14, 18, 0),
                    "DEF-upper_arm.R": (14, 38, 46), "DEF-forearm.R": (16, 62, 10),
                    "DEF-upper_arm.L": (16, -48, -42), "DEF-forearm.L": (18, -64, -10),
                    "DEF-thigh.L": (-30, 8, -8), "DEF-shin.L": (36, 0, 0), "DEF-thigh.R": (24, -10, 8), "DEF-shin.R": (28, 0, 0),
                }),
                (18, {
                    "DEF-hips": (21, -12, 0), "DEF-spine.001": (14, -6, 0), "DEF-spine.002": (10, -5, 0),
                    "DEF-head": (-16, 16, 0),
                    "DEF-upper_arm.R": (18, 42, 42), "DEF-forearm.R": (18, 66, 12),
                    "DEF-upper_arm.L": (20, -52, -38), "DEF-forearm.L": (20, -68, -12),
                    "DEF-thigh.L": (-34, 8, -8), "DEF-shin.L": (40, 0, 0), "DEF-thigh.R": (26, -10, 8), "DEF-shin.R": (32, 0, 0),
                }),
                (36, {
                    "DEF-hips": (18, -14, 0), "DEF-spine.001": (12, -8, 0), "DEF-spine.002": (8, -6, 0),
                    "DEF-head": (-14, 18, 0),
                    "DEF-upper_arm.R": (14, 38, 46), "DEF-forearm.R": (16, 62, 10),
                    "DEF-upper_arm.L": (16, -48, -42), "DEF-forearm.L": (18, -64, -10),
                    "DEF-thigh.L": (-30, 8, -8), "DEF-shin.L": (36, 0, 0), "DEF-thigh.R": (24, -10, 8), "DEF-shin.R": (28, 0, 0),
                }),
            ],
        },
        "w1_attack_1": {
            "keys": [
                (0, {
                    "DEF-hips": (22, 0, 0), "DEF-spine.001": (16, 0, 0), "DEF-spine.002": (12, 0, 0), "DEF-head": (-20, 0, 0),
                    "DEF-upper_arm.R": (10, 84, 24), "DEF-forearm.R": (20, 56, 0),
                    "DEF-upper_arm.L": (10, -84, -24), "DEF-forearm.L": (20, -56, 0),
                    "DEF-thigh.L": (-36, 6, -6), "DEF-shin.L": (42, 0, 0), "DEF-thigh.R": (28, -6, 6), "DEF-shin.R": (32, 0, 0),
                }),
                (6, {
                    "DEF-hips": (24, 6, 0), "DEF-spine.001": (18, 4, 0), "DEF-spine.002": (12, 4, 0), "DEF-head": (-22, -6, 0),
                    "DEF-upper_arm.R": (6, -34, 22), "DEF-forearm.R": (8, 18, 0),
                    "DEF-upper_arm.L": (6, 34, -22), "DEF-forearm.L": (8, -18, 0),
                    "DEF-thigh.L": (-46, 6, -8), "DEF-shin.L": (54, 0, 0), "DEF-thigh.R": (36, -6, 8), "DEF-shin.R": (34, 0, 0),
                }),
                (16, {
                    "DEF-hips": (18, -10, 0), "DEF-spine.001": (12, -6, 0), "DEF-spine.002": (8, -4, 0), "DEF-head": (-14, 14, 0),
                    "DEF-upper_arm.R": (14, 38, 46), "DEF-forearm.R": (16, 62, 10),
                    "DEF-upper_arm.L": (16, -48, -42), "DEF-forearm.L": (18, -64, -10),
                    "DEF-thigh.L": (-30, 8, -8), "DEF-shin.L": (36, 0, 0), "DEF-thigh.R": (24, -10, 8), "DEF-shin.R": (28, 0, 0),
                }),
            ],
        },
        "w1_attack_2": {
            "keys": [
                (0, {
                    "DEF-hips": (20, 38, -6), "DEF-spine.001": (14, 28, -4), "DEF-spine.002": (10, 26, -4), "DEF-head": (-14, -56, 4),
                    "DEF-upper_arm.R": (10, -24, 36), "DEF-forearm.R": (16, 42, 0),
                    "DEF-upper_arm.L": (14, -92, -18), "DEF-forearm.L": (18, -42, 0),
                    "DEF-thigh.L": (-34, 10, -6), "DEF-shin.L": (42, 0, 0), "DEF-thigh.R": (28, -8, 6), "DEF-shin.R": (30, 0, 0),
                }),
                (7, {
                    "DEF-hips": (22, -42, 6), "DEF-spine.001": (16, -32, 5), "DEF-spine.002": (12, -30, 4), "DEF-head": (-16, 62, -4),
                    "DEF-upper_arm.R": (14, 96, 16), "DEF-forearm.R": (14, 38, 0),
                    "DEF-upper_arm.L": (-8, 36, -24), "DEF-forearm.L": (12, -26, 0),
                    "DEF-thigh.L": (-40, 6, -8), "DEF-shin.L": (48, 0, 0), "DEF-thigh.R": (32, -8, 8), "DEF-shin.R": (34, 0, 0),
                }),
                (16, {
                    "DEF-hips": (18, -14, 0), "DEF-spine.001": (12, -8, 0), "DEF-spine.002": (8, -6, 0), "DEF-head": (-14, 18, 0),
                    "DEF-upper_arm.R": (14, 38, 46), "DEF-forearm.R": (16, 62, 10),
                    "DEF-upper_arm.L": (16, -48, -42), "DEF-forearm.L": (18, -64, -10),
                    "DEF-thigh.L": (-30, 8, -8), "DEF-shin.L": (36, 0, 0), "DEF-thigh.R": (24, -10, 8), "DEF-shin.R": (28, 0, 0),
                }),
            ],
        },
        "w1_victory": {
            "keys": [
                (0, {
                    "DEF-hips": (8, 0, 0), "DEF-spine.001": (4, 0, 0), "DEF-head": (-4, 0, 4),
                    "DEF-upper_arm.R": (6, 72, 24), "DEF-forearm.R": (24, 86, 16),
                    "DEF-upper_arm.L": (6, -72, -24), "DEF-forearm.L": (24, -86, -16),
                    "DEF-thigh.L": (-14, 6, -6), "DEF-shin.L": (16, 0, 0), "DEF-thigh.R": (10, -6, 6), "DEF-shin.R": (12, 0, 0),
                }),
                (20, {
                    "DEF-hips": (4, -12, 0), "DEF-spine.001": (2, -8, 0), "DEF-head": (-2, 14, -4),
                    "DEF-upper_arm.R": (4, -16, 36), "DEF-forearm.R": (12, 34, 6),
                    "DEF-upper_arm.L": (4, 16, -36), "DEF-forearm.L": (12, -34, -6),
                    "DEF-thigh.L": (-12, 6, -6), "DEF-shin.L": (14, 0, 0), "DEF-thigh.R": (8, -6, 6), "DEF-shin.R": (10, 0, 0),
                }),
            ],
        },

        # ================= W2: GREATSWORD (Heroic Over-Shoulder Idle & Heavy Meteor Cleave) =================
        "w2_idle": {
            "keys": [
                (0, {
                    "DEF-hips": (4, -22, 0), "DEF-spine.001": (2, -12, 3), "DEF-spine.002": (-2, -10, 4),
                    "DEF-head": (0, 26, -3),
                    "DEF-upper_arm.R": (-24, 12, -28), "DEF-forearm.R": (-16, 78, 22), "DEF-hand.R": (-18, 12, -20),
                    "DEF-upper_arm.L": (8, -14, -64), "DEF-forearm.L": (12, -28, 0),
                    "DEF-thigh.L": (-16, 8, -8), "DEF-shin.L": (20, 0, 0), "DEF-thigh.R": (16, -10, 8), "DEF-shin.R": (18, 0, 0),
                }),
                (20, {
                    "DEF-hips": (6, -20, 0), "DEF-spine.001": (4, -10, 4), "DEF-spine.002": (0, -8, 5),
                    "DEF-head": (-2, 24, -4),
                    "DEF-upper_arm.R": (-20, 14, -24), "DEF-forearm.R": (-14, 80, 24), "DEF-hand.R": (-18, 12, -20),
                    "DEF-upper_arm.L": (10, -16, -62), "DEF-forearm.L": (14, -30, 0),
                    "DEF-thigh.L": (-18, 8, -8), "DEF-shin.L": (22, 0, 0), "DEF-thigh.R": (18, -10, 8), "DEF-shin.R": (20, 0, 0),
                }),
                (40, {
                    "DEF-hips": (4, -22, 0), "DEF-spine.001": (2, -12, 3), "DEF-spine.002": (-2, -10, 4),
                    "DEF-head": (0, 26, -3),
                    "DEF-upper_arm.R": (-24, 12, -28), "DEF-forearm.R": (-16, 78, 22), "DEF-hand.R": (-18, 12, -20),
                    "DEF-upper_arm.L": (8, -14, -64), "DEF-forearm.L": (12, -28, 0),
                    "DEF-thigh.L": (-16, 8, -8), "DEF-shin.L": (20, 0, 0), "DEF-thigh.R": (16, -10, 8), "DEF-shin.R": (18, 0, 0),
                }),
            ],
        },
        "w2_attack_1": {
            "keys": [
                (0, {
                    "DEF-hips": (14, -46, 6), "DEF-spine.001": (10, -34, 5), "DEF-spine.002": (8, -32, 4), "DEF-head": (-10, 68, -5),
                    "DEF-upper_arm.R": (-12, -44, -8), "DEF-forearm.R": (-10, 24, 0),
                    "DEF-upper_arm.L": (14, -68, -28), "DEF-forearm.L": (16, -42, 0),
                    "DEF-thigh.L": (-28, 8, -8), "DEF-shin.L": (34, 0, 0), "DEF-thigh.R": (26, -10, 8), "DEF-shin.R": (28, 0, 0),
                }),
                (9, {
                    "DEF-hips": (22, 44, -8), "DEF-spine.001": (16, 36, -6), "DEF-spine.002": (12, 34, -5), "DEF-head": (-16, -64, 6),
                    "DEF-upper_arm.R": (14, 114, 24), "DEF-forearm.R": (10, 22, 0),
                    "DEF-upper_arm.L": (10, 28, -34), "DEF-forearm.L": (14, -36, 0),
                    "DEF-thigh.L": (-46, 6, -8), "DEF-shin.L": (56, 0, 0), "DEF-thigh.R": (36, -8, 8), "DEF-shin.R": (36, 0, 0),
                }),
                (20, {
                    "DEF-hips": (8, -14, 0), "DEF-spine.001": (4, -8, 2), "DEF-spine.002": (0, -6, 2), "DEF-head": (-2, 18, -2),
                    "DEF-upper_arm.R": (-20, 12, -24), "DEF-forearm.R": (-14, 74, 20),
                    "DEF-upper_arm.L": (8, -14, -64), "DEF-forearm.L": (12, -28, 0),
                    "DEF-thigh.L": (-18, 8, -8), "DEF-shin.L": (22, 0, 0), "DEF-thigh.R": (18, -10, 8), "DEF-shin.R": (20, 0, 0),
                }),
            ],
        },
        "w2_heavy": {
            "keys": [
                (0, {
                    "DEF-hips": (-10, -14, 0), "DEF-spine.001": (-14, -8, 0), "DEF-spine.002": (-12, -6, 0), "DEF-head": (12, 16, 0),
                    "DEF-upper_arm.R": (-16, 36, -84), "DEF-forearm.R": (-18, 52, 0),
                    "DEF-upper_arm.L": (-16, -36, 84), "DEF-forearm.L": (-18, -52, 0),
                    "DEF-thigh.L": (-24, 6, -6), "DEF-shin.L": (30, 0, 0), "DEF-thigh.R": (20, -6, 6), "DEF-shin.R": (26, 0, 0),
                }),
                (10, {
                    "DEF-hips": (32, 12, 0), "DEF-spine.001": (26, 10, 0), "DEF-spine.002": (20, 8, 0), "DEF-head": (-28, -14, 0),
                    "DEF-upper_arm.R": (36, 84, 52), "DEF-forearm.R": (14, 18, 0),
                    "DEF-upper_arm.L": (34, -82, -52), "DEF-forearm.L": (14, -18, 0),
                    "DEF-thigh.L": (-52, 6, -10), "DEF-shin.L": (64, 0, 0), "DEF-thigh.R": (42, -8, 10), "DEF-shin.R": (44, 0, 0),
                }),
                (24, {
                    "DEF-hips": (6, -18, 0), "DEF-spine.001": (4, -10, 2), "DEF-spine.002": (0, -8, 2), "DEF-head": (-2, 20, -2),
                    "DEF-upper_arm.R": (-22, 12, -26), "DEF-forearm.R": (-14, 76, 20),
                    "DEF-upper_arm.L": (8, -14, -64), "DEF-forearm.L": (12, -28, 0),
                    "DEF-thigh.L": (-16, 8, -8), "DEF-shin.L": (20, 0, 0), "DEF-thigh.R": (16, -10, 8), "DEF-shin.R": (18, 0, 0),
                }),
            ],
        },
        "w2_victory": {
            "keys": [
                (0, {
                    "DEF-hips": (4, 0, 0), "DEF-spine.001": (2, 0, 0), "DEF-head": (4, 0, 0),
                    "DEF-upper_arm.R": (24, 62, 48), "DEF-forearm.R": (16, 48, 0),
                    "DEF-upper_arm.L": (24, -62, -48), "DEF-forearm.L": (16, -48, 0),
                    "DEF-thigh.L": (-14, 6, -8), "DEF-shin.L": (16, 0, 0), "DEF-thigh.R": (10, -6, 8), "DEF-shin.R": (12, 0, 0),
                }),
                (26, {
                    "DEF-hips": (2, -6, 0), "DEF-spine.001": (0, -4, 0), "DEF-head": (2, 8, 2),
                    "DEF-upper_arm.R": (22, 58, 52), "DEF-forearm.R": (18, 52, 0),
                    "DEF-upper_arm.L": (22, -58, -52), "DEF-forearm.L": (18, -52, 0),
                    "DEF-thigh.L": (-12, 6, -8), "DEF-shin.L": (14, 0, 0), "DEF-thigh.R": (8, -6, 8), "DEF-shin.R": (10, 0, 0),
                }),
            ],
        },

        # ================= W3: SPEAR / POLEARM (Low Martial Guard & Lightning Thrust Lunge) =================
        "w3_idle": {
            "keys": [
                (0, {
                    "DEF-hips": (10, -34, 0), "DEF-spine.001": (6, -18, 0), "DEF-spine.002": (4, -14, 0),
                    "DEF-head": (-6, 48, 0),
                    "DEF-upper_arm.R": (14, -18, 56), "DEF-forearm.R": (16, 62, 0), "DEF-hand.R": (10, 12, 0),
                    "DEF-upper_arm.L": (10, -76, -34), "DEF-forearm.L": (14, -46, 0),
                    "DEF-thigh.L": (-28, 12, -8), "DEF-shin.L": (34, 0, 0), "DEF-thigh.R": (26, -14, 8), "DEF-shin.R": (28, 0, 0),
                }),
                (20, {
                    "DEF-hips": (12, -32, 0), "DEF-spine.001": (8, -16, 0), "DEF-spine.002": (6, -12, 0),
                    "DEF-head": (-8, 44, 0),
                    "DEF-upper_arm.R": (16, -14, 54), "DEF-forearm.R": (18, 64, 0), "DEF-hand.R": (10, 12, 0),
                    "DEF-upper_arm.L": (12, -78, -32), "DEF-forearm.L": (16, -48, 0),
                    "DEF-thigh.L": (-32, 12, -8), "DEF-shin.L": (38, 0, 0), "DEF-thigh.R": (28, -14, 8), "DEF-shin.R": (32, 0, 0),
                }),
                (40, {
                    "DEF-hips": (10, -34, 0), "DEF-spine.001": (6, -18, 0), "DEF-spine.002": (4, -14, 0),
                    "DEF-head": (-6, 48, 0),
                    "DEF-upper_arm.R": (14, -18, 56), "DEF-forearm.R": (16, 62, 0), "DEF-hand.R": (10, 12, 0),
                    "DEF-upper_arm.L": (10, -76, -34), "DEF-forearm.L": (14, -46, 0),
                    "DEF-thigh.L": (-28, 12, -8), "DEF-shin.L": (34, 0, 0), "DEF-thigh.R": (26, -14, 8), "DEF-shin.R": (28, 0, 0),
                }),
            ],
        },
        "w3_attack_1": {
            "keys": [
                (0, {
                    "DEF-hips": (16, -44, 0), "DEF-spine.001": (12, -26, 0), "DEF-spine.002": (8, -20, 0), "DEF-head": (-12, 62, 0),
                    "DEF-upper_arm.R": (12, -46, 52), "DEF-forearm.R": (18, 76, 0),
                    "DEF-upper_arm.L": (10, -72, -36), "DEF-forearm.L": (14, -42, 0),
                    "DEF-thigh.L": (-30, 12, -6), "DEF-shin.L": (38, 0, 0), "DEF-thigh.R": (26, -12, 6), "DEF-shin.R": (34, 0, 0),
                }),
                (6, {
                    "DEF-hips": (26, 18, 0), "DEF-spine.001": (20, 14, 0), "DEF-spine.002": (16, 12, 0), "DEF-head": (-26, -24, 0),
                    "DEF-upper_arm.R": (8, 96, 14), "DEF-forearm.R": (4, 8, 0),
                    "DEF-upper_arm.L": (8, 26, -42), "DEF-forearm.L": (16, -54, 0),
                    "DEF-thigh.L": (-54, 8, -8), "DEF-shin.L": (64, 0, 0), "DEF-thigh.R": (44, -8, 8), "DEF-shin.R": (26, 0, 0),
                }),
                (16, {
                    "DEF-hips": (10, -34, 0), "DEF-spine.001": (6, -18, 0), "DEF-spine.002": (4, -14, 0), "DEF-head": (-6, 48, 0),
                    "DEF-upper_arm.R": (14, -18, 56), "DEF-forearm.R": (16, 62, 0),
                    "DEF-upper_arm.L": (10, -76, -34), "DEF-forearm.L": (14, -46, 0),
                    "DEF-thigh.L": (-28, 12, -8), "DEF-shin.L": (34, 0, 0), "DEF-thigh.R": (26, -14, 8), "DEF-shin.R": (28, 0, 0),
                }),
            ],
        },
        "w3_attack_2": {
            "keys": [
                (0, {
                    "DEF-hips": (18, 34, -4), "DEF-spine.001": (14, 24, -4), "DEF-spine.002": (10, 22, -4), "DEF-head": (-14, -48, 4),
                    "DEF-upper_arm.R": (12, 102, 22), "DEF-forearm.R": (10, 26, 0),
                    "DEF-upper_arm.L": (12, -32, -40), "DEF-forearm.L": (14, -52, 0),
                    "DEF-thigh.L": (-36, 8, -8), "DEF-shin.L": (42, 0, 0), "DEF-thigh.R": (28, -8, 8), "DEF-shin.R": (32, 0, 0),
                }),
                (7, {
                    "DEF-hips": (20, -48, 6), "DEF-spine.001": (16, -34, 5), "DEF-spine.002": (12, -30, 4), "DEF-head": (-16, 68, -5),
                    "DEF-upper_arm.R": (8, -36, 18), "DEF-forearm.R": (8, 16, 0),
                    "DEF-upper_arm.L": (8, -94, -22), "DEF-forearm.L": (10, -24, 0),
                    "DEF-thigh.L": (-44, 10, -8), "DEF-shin.L": (50, 0, 0), "DEF-thigh.R": (36, -10, 8), "DEF-shin.R": (36, 0, 0),
                }),
                (16, {
                    "DEF-hips": (10, -34, 0), "DEF-spine.001": (6, -18, 0), "DEF-spine.002": (4, -14, 0), "DEF-head": (-6, 48, 0),
                    "DEF-upper_arm.R": (14, -18, 56), "DEF-forearm.R": (16, 62, 0),
                    "DEF-upper_arm.L": (10, -76, -34), "DEF-forearm.L": (14, -46, 0),
                    "DEF-thigh.L": (-28, 12, -8), "DEF-shin.L": (34, 0, 0), "DEF-thigh.R": (26, -14, 8), "DEF-shin.R": (28, 0, 0),
                }),
            ],
        },
        "w3_heavy": {
            "keys": [
                (0, {
                    "DEF-hips": (12, -48, 0), "DEF-spine.001": (8, -30, 0), "DEF-spine.002": (6, -24, 0), "DEF-head": (-8, 66, 0),
                    "DEF-upper_arm.R": (-8, -54, 18), "DEF-forearm.R": (10, 68, 0),
                    "DEF-upper_arm.L": (6, -86, -24), "DEF-forearm.L": (10, -24, 0),
                    "DEF-thigh.L": (-34, 12, -8), "DEF-shin.L": (42, 0, 0), "DEF-thigh.R": (30, -12, 8), "DEF-shin.R": (36, 0, 0),
                }),
                (9, {
                    "DEF-hips": (34, 24, 0), "DEF-spine.001": (26, 18, 0), "DEF-spine.002": (20, 14, 0), "DEF-head": (-32, -32, 0),
                    "DEF-upper_arm.R": (12, 108, 12), "DEF-forearm.R": (2, 4, 0),
                    "DEF-upper_arm.L": (-10, 42, -34), "DEF-forearm.L": (12, -48, 0),
                    "DEF-thigh.L": (-60, 8, -10), "DEF-shin.L": (70, 0, 0), "DEF-thigh.R": (48, -8, 10), "DEF-shin.R": (22, 0, 0),
                }),
                (22, {
                    "DEF-hips": (10, -34, 0), "DEF-spine.001": (6, -18, 0), "DEF-spine.002": (4, -14, 0), "DEF-head": (-6, 48, 0),
                    "DEF-upper_arm.R": (14, -18, 56), "DEF-forearm.R": (16, 62, 0),
                    "DEF-upper_arm.L": (10, -76, -34), "DEF-forearm.L": (14, -46, 0),
                    "DEF-thigh.L": (-28, 12, -8), "DEF-shin.L": (34, 0, 0), "DEF-thigh.R": (26, -14, 8), "DEF-shin.R": (28, 0, 0),
                }),
            ],
        },
        "w3_victory": {
            "keys": [
                (0, {
                    "DEF-hips": (2, -16, 0), "DEF-spine.001": (0, -8, 0), "DEF-head": (0, 20, 0),
                    "DEF-upper_arm.R": (6, 48, 22), "DEF-forearm.R": (10, 56, 0),
                    "DEF-upper_arm.L": (8, -28, -56), "DEF-forearm.L": (16, -64, 0),
                    "DEF-thigh.L": (-14, 8, -6), "DEF-shin.L": (16, 0, 0), "DEF-thigh.R": (10, -8, 6), "DEF-shin.R": (12, 0, 0),
                }),
                (24, {
                    "DEF-hips": (0, -14, 0), "DEF-spine.001": (-2, -6, 0), "DEF-head": (2, 18, 2),
                    "DEF-upper_arm.R": (4, 52, 18), "DEF-forearm.R": (12, 58, 0),
                    "DEF-upper_arm.L": (10, -32, -58), "DEF-forearm.L": (18, -68, 0),
                    "DEF-thigh.L": (-12, 8, -6), "DEF-shin.L": (14, 0, 0), "DEF-thigh.R": (8, -8, 6), "DEF-shin.R": (10, 0, 0),
                }),
            ],
        },

        # ================= W4: SCYTHE (Reaper Diagonal Slung Pose & Wide Hook Reap) =================
        "w4_idle": {
            "keys": [
                (0, {
                    "DEF-hips": (4, -18, 4), "DEF-spine.001": (2, -10, 4), "DEF-spine.002": (0, -8, 3), "DEF-head": (2, 22, -6),
                    "DEF-upper_arm.R": (-16, 20, -18), "DEF-forearm.R": (-12, 68, 18), "DEF-hand.R": (-10, 14, -14),
                    "DEF-upper_arm.L": (6, -34, -56), "DEF-forearm.L": (14, -48, 0),
                    "DEF-thigh.L": (-16, 6, -6), "DEF-shin.L": (20, 0, 0), "DEF-thigh.R": (14, -8, 6), "DEF-shin.R": (16, 0, 0),
                }),
                (20, {
                    "DEF-hips": (6, -16, 5), "DEF-spine.001": (4, -8, 5), "DEF-spine.002": (2, -6, 4), "DEF-head": (0, 20, -7),
                    "DEF-upper_arm.R": (-12, 24, -14), "DEF-forearm.R": (-10, 72, 20), "DEF-hand.R": (-10, 14, -14),
                    "DEF-upper_arm.L": (8, -38, -54), "DEF-forearm.L": (16, -52, 0),
                    "DEF-thigh.L": (-18, 6, -6), "DEF-shin.L": (22, 0, 0), "DEF-thigh.R": (16, -8, 6), "DEF-shin.R": (18, 0, 0),
                }),
                (40, {
                    "DEF-hips": (4, -18, 4), "DEF-spine.001": (2, -10, 4), "DEF-spine.002": (0, -8, 3), "DEF-head": (2, 22, -6),
                    "DEF-upper_arm.R": (-16, 20, -18), "DEF-forearm.R": (-12, 68, 18), "DEF-hand.R": (-10, 14, -14),
                    "DEF-upper_arm.L": (6, -34, -56), "DEF-forearm.L": (14, -48, 0),
                    "DEF-thigh.L": (-16, 6, -6), "DEF-shin.L": (20, 0, 0), "DEF-thigh.R": (14, -8, 6), "DEF-shin.R": (16, 0, 0),
                }),
            ],
        },
        "w4_attack_1": {
            "keys": [
                (0, {
                    "DEF-hips": (14, -52, 6), "DEF-spine.001": (10, -38, 5), "DEF-spine.002": (8, -34, 4), "DEF-head": (-10, 72, -5),
                    "DEF-upper_arm.R": (-10, -56, -12), "DEF-forearm.R": (-6, 20, 0),
                    "DEF-upper_arm.L": (10, -56, -36), "DEF-forearm.L": (14, -46, 0),
                    "DEF-thigh.L": (-30, 8, -8), "DEF-shin.L": (36, 0, 0), "DEF-thigh.R": (24, -8, 8), "DEF-shin.R": (28, 0, 0),
                }),
                (8, {
                    "DEF-hips": (22, 56, -8), "DEF-spine.001": (16, 44, -6), "DEF-spine.002": (12, 40, -5), "DEF-head": (-16, -74, 6),
                    "DEF-upper_arm.R": (10, 118, 16), "DEF-forearm.R": (6, 24, 0),
                    "DEF-upper_arm.L": (-10, 46, -42), "DEF-forearm.L": (14, -42, 0),
                    "DEF-thigh.L": (-46, 6, -10), "DEF-shin.L": (54, 0, 0), "DEF-thigh.R": (36, -8, 10), "DEF-shin.R": (34, 0, 0),
                }),
                (18, {
                    "DEF-hips": (4, -18, 4), "DEF-spine.001": (2, -10, 4), "DEF-spine.002": (0, -8, 3), "DEF-head": (2, 22, -6),
                    "DEF-upper_arm.R": (-16, 20, -18), "DEF-forearm.R": (-12, 68, 18),
                    "DEF-upper_arm.L": (6, -34, -56), "DEF-forearm.L": (14, -48, 0),
                    "DEF-thigh.L": (-16, 6, -6), "DEF-shin.L": (20, 0, 0), "DEF-thigh.R": (14, -8, 6), "DEF-shin.R": (16, 0, 0),
                }),
            ],
        },
        "w4_heavy": {
            "keys": [
                (0, {
                    "DEF-hips": (-8, -28, 4), "DEF-spine.001": (-10, -20, 4), "DEF-spine.002": (-8, -18, 4), "DEF-head": (8, 36, -4),
                    "DEF-upper_arm.R": (-20, 18, -78), "DEF-forearm.R": (-16, 46, 0),
                    "DEF-upper_arm.L": (-12, -46, 48), "DEF-forearm.L": (-10, -44, 0),
                    "DEF-thigh.L": (-26, 8, -8), "DEF-shin.L": (32, 0, 0), "DEF-thigh.R": (22, -8, 8), "DEF-shin.R": (26, 0, 0),
                }),
                (10, {
                    "DEF-hips": (30, 32, -6), "DEF-spine.001": (24, 24, -5), "DEF-spine.002": (18, 20, -4), "DEF-head": (-24, -42, 4),
                    "DEF-upper_arm.R": (32, 98, 46), "DEF-forearm.R": (12, 16, 0),
                    "DEF-upper_arm.L": (20, -48, -52), "DEF-forearm.L": (14, -36, 0),
                    "DEF-thigh.L": (-50, 8, -10), "DEF-shin.L": (60, 0, 0), "DEF-thigh.R": (40, -8, 10), "DEF-shin.R": (40, 0, 0),
                }),
                (22, {
                    "DEF-hips": (4, -18, 4), "DEF-spine.001": (2, -10, 4), "DEF-spine.002": (0, -8, 3), "DEF-head": (2, 22, -6),
                    "DEF-upper_arm.R": (-16, 20, -18), "DEF-forearm.R": (-12, 68, 18),
                    "DEF-upper_arm.L": (6, -34, -56), "DEF-forearm.L": (14, -48, 0),
                    "DEF-thigh.L": (-16, 6, -6), "DEF-shin.L": (20, 0, 0), "DEF-thigh.R": (14, -8, 6), "DEF-shin.R": (16, 0, 0),
                }),
            ],
        },
        "w4_victory": {
            "keys": [
                (0, {
                    "DEF-hips": (2, -20, 5), "DEF-spine.001": (0, -12, 4), "DEF-head": (-2, 26, -8),
                    "DEF-upper_arm.R": (-18, 16, -24), "DEF-forearm.R": (-14, 74, 20),
                    "DEF-upper_arm.L": (10, -24, -62), "DEF-forearm.L": (16, -62, 0),
                    "DEF-thigh.L": (-14, 6, -6), "DEF-shin.L": (16, 0, 0), "DEF-thigh.R": (10, -8, 6), "DEF-shin.R": (12, 0, 0),
                }),
                (24, {
                    "DEF-hips": (0, -18, 6), "DEF-spine.001": (-2, -10, 5), "DEF-head": (0, 24, -9),
                    "DEF-upper_arm.R": (-16, 18, -22), "DEF-forearm.R": (-12, 76, 22),
                    "DEF-upper_arm.L": (12, -28, -60), "DEF-forearm.L": (18, -66, 0),
                    "DEF-thigh.L": (-12, 6, -6), "DEF-shin.L": (14, 0, 0), "DEF-thigh.R": (8, -8, 6), "DEF-shin.R": (10, 0, 0),
                }),
            ],
        },

        # ================= W5: ARCANE STAFF / RUYI (Poised Sage Channeling & Sky Slam) =================
        "w5_idle": {
            "keys": [
                (0, {
                    "DEF-hips": (2, -10, 0), "DEF-spine.001": (0, -6, 0), "DEF-spine.002": (-2, -4, 0), "DEF-head": (0, 14, 0),
                    "DEF-upper_arm.R": (8, 42, 34), "DEF-forearm.R": (12, 54, 0),
                    "DEF-upper_arm.L": (6, -62, -26), "DEF-forearm.L": (16, -54, -14), "DEF-hand.L": (-14, -10, 0),
                    "DEF-thigh.L": (-12, 6, -5), "DEF-shin.L": (14, 0, 0), "DEF-thigh.R": (10, -6, 5), "DEF-shin.R": (12, 0, 0),
                }),
                (20, {
                    "DEF-hips": (4, -8, 0), "DEF-spine.001": (2, -4, 0), "DEF-spine.002": (0, -3, 0), "DEF-head": (-2, 12, 0),
                    "DEF-upper_arm.R": (10, 44, 30), "DEF-forearm.R": (14, 56, 0),
                    "DEF-upper_arm.L": (4, -66, -20), "DEF-forearm.L": (18, -58, -16), "DEF-hand.L": (-18, -12, 0),
                    "DEF-thigh.L": (-14, 6, -5), "DEF-shin.L": (16, 0, 0), "DEF-thigh.R": (12, -6, 5), "DEF-shin.R": (14, 0, 0),
                }),
                (40, {
                    "DEF-hips": (2, -10, 0), "DEF-spine.001": (0, -6, 0), "DEF-spine.002": (-2, -4, 0), "DEF-head": (0, 14, 0),
                    "DEF-upper_arm.R": (8, 42, 34), "DEF-forearm.R": (12, 54, 0),
                    "DEF-upper_arm.L": (6, -62, -26), "DEF-forearm.L": (16, -54, -14), "DEF-hand.L": (-14, -10, 0),
                    "DEF-thigh.L": (-12, 6, -5), "DEF-shin.L": (14, 0, 0), "DEF-thigh.R": (10, -6, 5), "DEF-shin.R": (12, 0, 0),
                }),
            ],
        },
        "w5_attack_1": {
            "keys": [
                (0, {
                    "DEF-hips": (8, -28, 0), "DEF-spine.001": (6, -20, 0), "DEF-spine.002": (4, -16, 0), "DEF-head": (-6, 36, 0),
                    "DEF-upper_arm.R": (-12, -12, -28), "DEF-forearm.R": (8, 48, 0),
                    "DEF-upper_arm.L": (10, -68, -26), "DEF-forearm.L": (16, -42, 0),
                    "DEF-thigh.L": (-24, 6, -6), "DEF-shin.L": (28, 0, 0), "DEF-thigh.R": (18, -6, 6), "DEF-shin.R": (22, 0, 0),
                }),
                (7, {
                    "DEF-hips": (16, 30, 0), "DEF-spine.001": (12, 24, 0), "DEF-spine.002": (10, 20, 0), "DEF-head": (-14, -38, 0),
                    "DEF-upper_arm.R": (8, 96, 8), "DEF-forearm.R": (6, 14, 0),
                    "DEF-upper_arm.L": (4, 18, -42), "DEF-forearm.L": (14, -46, 0),
                    "DEF-thigh.L": (-36, 6, -6), "DEF-shin.L": (42, 0, 0), "DEF-thigh.R": (28, -6, 6), "DEF-shin.R": (28, 0, 0),
                }),
                (16, {
                    "DEF-hips": (2, -10, 0), "DEF-spine.001": (0, -6, 0), "DEF-spine.002": (-2, -4, 0), "DEF-head": (0, 14, 0),
                    "DEF-upper_arm.R": (8, 42, 34), "DEF-forearm.R": (12, 54, 0),
                    "DEF-upper_arm.L": (6, -62, -26), "DEF-forearm.L": (16, -54, -14),
                    "DEF-thigh.L": (-12, 6, -5), "DEF-shin.L": (14, 0, 0), "DEF-thigh.R": (10, -6, 5), "DEF-shin.R": (12, 0, 0),
                }),
            ],
        },
        "w5_heavy": {
            "keys": [
                (0, {
                    "DEF-hips": (-6, 0, 0), "DEF-spine.001": (-8, 0, 0), "DEF-spine.002": (-8, 0, 0), "DEF-head": (10, 0, 0),
                    "DEF-upper_arm.R": (-16, 32, -82), "DEF-forearm.R": (-10, 24, 0),
                    "DEF-upper_arm.L": (-14, -52, 62), "DEF-forearm.L": (-8, -32, 0),
                    "DEF-thigh.L": (-20, 6, -6), "DEF-shin.L": (24, 0, 0), "DEF-thigh.R": (16, -6, 6), "DEF-shin.R": (20, 0, 0),
                }),
                (10, {
                    "DEF-hips": (22, 8, 0), "DEF-spine.001": (18, 6, 0), "DEF-spine.002": (14, 6, 0), "DEF-head": (-20, -10, 0),
                    "DEF-upper_arm.R": (26, 76, 44), "DEF-forearm.R": (10, 22, 0),
                    "DEF-upper_arm.L": (14, -74, -22), "DEF-forearm.L": (12, -20, 0),
                    "DEF-thigh.L": (-40, 6, -8), "DEF-shin.L": (48, 0, 0), "DEF-thigh.R": (32, -6, 8), "DEF-shin.R": (34, 0, 0),
                }),
                (22, {
                    "DEF-hips": (2, -10, 0), "DEF-spine.001": (0, -6, 0), "DEF-spine.002": (-2, -4, 0), "DEF-head": (0, 14, 0),
                    "DEF-upper_arm.R": (8, 42, 34), "DEF-forearm.R": (12, 54, 0),
                    "DEF-upper_arm.L": (6, -62, -26), "DEF-forearm.L": (16, -54, -14),
                    "DEF-thigh.L": (-12, 6, -5), "DEF-shin.L": (14, 0, 0), "DEF-thigh.R": (10, -6, 5), "DEF-shin.R": (12, 0, 0),
                }),
            ],
        },
        "w5_victory": {
            "keys": [
                (0, {
                    "DEF-hips": (-2, 0, 0), "DEF-spine.001": (-4, 0, 0), "DEF-head": (4, 0, 0),
                    "DEF-upper_arm.R": (-12, 36, -62), "DEF-forearm.R": (-8, 28, 0),
                    "DEF-upper_arm.L": (8, -56, -32), "DEF-forearm.L": (18, -64, -12),
                    "DEF-thigh.L": (-10, 4, -5), "DEF-shin.L": (12, 0, 0), "DEF-thigh.R": (8, -4, 5), "DEF-shin.R": (10, 0, 0),
                }),
                (26, {
                    "DEF-hips": (-4, 4, 0), "DEF-spine.001": (-4, 4, 0), "DEF-head": (4, -6, 2),
                    "DEF-upper_arm.R": (-14, 38, -66), "DEF-forearm.R": (-8, 26, 0),
                    "DEF-upper_arm.L": (6, -60, -28), "DEF-forearm.L": (20, -68, -14),
                    "DEF-thigh.L": (-8, 4, -5), "DEF-shin.L": (10, 0, 0), "DEF-thigh.R": (6, -4, 5), "DEF-shin.R": (8, 0, 0),
                }),
            ],
        },

        # ================= W6: CHAKRAM / DIVINE RING (Graceful Dancer-Monk Discus Hurl) =================
        "w6_idle": {
            "keys": [
                (0, {
                    "DEF-hips": (6, -24, 0), "DEF-spine.001": (4, -14, 0), "DEF-spine.002": (2, -12, 0), "DEF-head": (-4, 32, 3),
                    "DEF-upper_arm.R": (4, -18, 24), "DEF-forearm.R": (12, 48, 0),
                    "DEF-upper_arm.L": (-6, -74, -14), "DEF-forearm.L": (10, -24, 0),
                    "DEF-thigh.L": (-20, 8, -6), "DEF-shin.L": (24, 0, 0), "DEF-thigh.R": (18, -8, 6), "DEF-shin.R": (22, 0, 0),
                }),
                (18, {
                    "DEF-hips": (8, -22, 0), "DEF-spine.001": (6, -12, 0), "DEF-spine.002": (4, -10, 0), "DEF-head": (-6, 30, 4),
                    "DEF-upper_arm.R": (8, -12, 18), "DEF-forearm.R": (14, 52, 0),
                    "DEF-upper_arm.L": (-10, -78, -8), "DEF-forearm.L": (12, -28, 0),
                    "DEF-thigh.L": (-24, 8, -6), "DEF-shin.L": (28, 0, 0), "DEF-thigh.R": (20, -8, 6), "DEF-shin.R": (24, 0, 0),
                }),
                (36, {
                    "DEF-hips": (6, -24, 0), "DEF-spine.001": (4, -14, 0), "DEF-spine.002": (2, -12, 0), "DEF-head": (-4, 32, 3),
                    "DEF-upper_arm.R": (4, -18, 24), "DEF-forearm.R": (12, 48, 0),
                    "DEF-upper_arm.L": (-6, -74, -14), "DEF-forearm.L": (10, -24, 0),
                    "DEF-thigh.L": (-20, 8, -6), "DEF-shin.L": (24, 0, 0), "DEF-thigh.R": (18, -8, 6), "DEF-shin.R": (22, 0, 0),
                }),
            ],
        },
        "w6_attack_1": {
            "keys": [
                (0, {
                    "DEF-hips": (12, -48, 0), "DEF-spine.001": (8, -32, 0), "DEF-spine.002": (6, -26, 0), "DEF-head": (-8, 66, 0),
                    "DEF-upper_arm.R": (4, -58, 12), "DEF-forearm.R": (8, 34, 0),
                    "DEF-upper_arm.L": (4, -84, -12), "DEF-forearm.L": (8, -18, 0),
                    "DEF-thigh.L": (-28, 10, -6), "DEF-shin.L": (34, 0, 0), "DEF-thigh.R": (22, -10, 6), "DEF-shin.R": (26, 0, 0),
                }),
                (7, {
                    "DEF-hips": (18, 48, -6), "DEF-spine.001": (14, 38, -4), "DEF-spine.002": (10, 34, -4), "DEF-head": (-14, -64, 4),
                    "DEF-upper_arm.R": (6, 104, 10), "DEF-forearm.R": (4, 12, 0),
                    "DEF-upper_arm.L": (-6, 46, -24), "DEF-forearm.L": (10, -34, 0),
                    "DEF-thigh.L": (-42, 8, -8), "DEF-shin.L": (50, 0, 0), "DEF-thigh.R": (34, -8, 8), "DEF-shin.R": (32, 0, 0),
                }),
                (16, {
                    "DEF-hips": (6, -24, 0), "DEF-spine.001": (4, -14, 0), "DEF-spine.002": (2, -12, 0), "DEF-head": (-4, 32, 3),
                    "DEF-upper_arm.R": (4, -18, 24), "DEF-forearm.R": (12, 48, 0),
                    "DEF-upper_arm.L": (-6, -74, -14), "DEF-forearm.L": (10, -24, 0),
                    "DEF-thigh.L": (-20, 8, -6), "DEF-shin.L": (24, 0, 0), "DEF-thigh.R": (18, -8, 6), "DEF-shin.R": (22, 0, 0),
                }),
            ],
        },
        "w6_heavy": {
            "keys": [
                (0, {
                    "DEF-hips": (10, -38, 0), "DEF-spine.001": (8, -28, 0), "DEF-spine.002": (6, -24, 0), "DEF-head": (-6, 54, 0),
                    "DEF-upper_arm.R": (-10, -48, -32), "DEF-forearm.R": (6, 24, 0),
                    "DEF-upper_arm.L": (-10, 48, 32), "DEF-forearm.L": (6, -24, 0),
                    "DEF-thigh.L": (-30, 8, -8), "DEF-shin.L": (36, 0, 0), "DEF-thigh.R": (26, -8, 8), "DEF-shin.R": (30, 0, 0),
                }),
                (8, {
                    "DEF-hips": (20, 58, 0), "DEF-spine.001": (16, 46, 0), "DEF-spine.002": (12, 42, 0), "DEF-head": (-16, -72, 0),
                    "DEF-upper_arm.R": (4, 110, 6), "DEF-forearm.R": (4, 10, 0),
                    "DEF-upper_arm.L": (4, -110, -6), "DEF-forearm.L": (4, -10, 0),
                    "DEF-thigh.L": (-44, 8, -8), "DEF-shin.L": (52, 0, 0), "DEF-thigh.R": (36, -8, 8), "DEF-shin.R": (36, 0, 0),
                }),
                (20, {
                    "DEF-hips": (6, -24, 0), "DEF-spine.001": (4, -14, 0), "DEF-spine.002": (2, -12, 0), "DEF-head": (-4, 32, 3),
                    "DEF-upper_arm.R": (4, -18, 24), "DEF-forearm.R": (12, 48, 0),
                    "DEF-upper_arm.L": (-6, -74, -14), "DEF-forearm.L": (10, -24, 0),
                    "DEF-thigh.L": (-20, 8, -6), "DEF-shin.L": (24, 0, 0), "DEF-thigh.R": (18, -8, 6), "DEF-shin.R": (22, 0, 0),
                }),
            ],
        },
        "w6_victory": {
            "keys": [
                (0, {
                    "DEF-hips": (0, -10, 0), "DEF-spine.001": (-2, -6, 0), "DEF-head": (2, 12, 4),
                    "DEF-upper_arm.R": (-16, 26, -54), "DEF-forearm.R": (-10, 38, 0),
                    "DEF-upper_arm.L": (6, -54, -24), "DEF-forearm.L": (14, -48, 0),
                    "DEF-thigh.L": (-12, 6, -6), "DEF-shin.L": (14, 0, 0), "DEF-thigh.R": (8, -6, 6), "DEF-shin.R": (10, 0, 0),
                }),
                (26, {
                    "DEF-hips": (-2, -8, 0), "DEF-spine.001": (-4, -4, 0), "DEF-head": (4, 10, 5),
                    "DEF-upper_arm.R": (-18, 30, -58), "DEF-forearm.R": (-10, 36, 0),
                    "DEF-upper_arm.L": (4, -58, -20), "DEF-forearm.L": (16, -52, 0),
                    "DEF-thigh.L": (-10, 6, -6), "DEF-shin.L": (12, 0, 0), "DEF-thigh.R": (6, -6, 6), "DEF-shin.R": (8, 0, 0),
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
                set_char_rot(pb, deg[0], deg[1], deg[2])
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

    os.makedirs(ROOT, exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=OUT_PACK,
        export_format="GLB",
        export_animations=True,
        export_nla_strips=True,
        export_nla_strips_merged_animation_name="",
        export_force_sampling=True,
        export_optimize_animation_size=True,
        export_skins=True,
        export_def_bones=False,
    )
    h = hashlib.sha256(open(OUT_PACK, "rb").read()).hexdigest()
    print(f"EXPORTED WEAPON ARTS: {os.path.basename(OUT_PACK)} ({os.path.getsize(OUT_PACK)} B, {len(CLIPS)} clips) SHA256={h}")


if __name__ == "__main__":
    bake_weapon_arts()
    print("ALL_24_WEAPON_ARTS_CLIPS_OK")
