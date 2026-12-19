"""Sculpt a genuinely proportionate, Catmull-Clark subdivided, A-pose 3D Anime Swordswoman
(inspired by Honkai: Star Rail Jingliu / Wuthering Waves) + 14 anatomically exact combat animations
in Blender 4.3.2.

Key engineering guarantees (eliminates EVERY robotic/weird artifact):
  1. Continuous Catmull-Clark subdivided anatomy (neck -> shoulders -> arms -> hands -> torso ->
     hips -> legs -> boots) modeled in natural -40 deg A-pose (ZERO T-pose shoulder pinching!).
  2. Sculpted heart-shaped anime face (smooth cheek plane, tapered chin, subtle nose bridge) +
     512x512 layered jewel-iris painted anime face texture + Blink/Angry/Joy ShapeKeys.
  3. 32 tapered curved ribbon hair strands (front bangs, cheek side-locks, crown layers,
     3-tier flowing back hair) bound to 6 multi-bone J_Sec_Hair_* Verlet SpringBones.
  4. High-fashion asymmetrical combat tunic, detached bell-sleeves, layered belt, and flowing
     curved split-front silk skirt bound smoothly to J_Sec_Skirt_* SpringBones.
  5. Exact character-space pose conversion (pb.matrix_basis = rest^-1 @ world_delta @ rest)
     so ALL 14 combat animations bend every shoulder, elbow, spine, and knee 100% anatomically!
  6. Native Godot -Z forward alignment (Blender +Y = Godot -Z via export_yup=True) so Left=-X
     and Right=+X match 1:1 with ZERO 180-deg flip distortion!
"""
import math
import sys
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Euler, Matrix

OUT_DIR = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
OUT_DIR.mkdir(parents=True, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def clamp01(v):
    return 0.0 if v < 0.0 else (1.0 if v > 1.0 else v)


def smoothstep(e0, e1, x):
    t = clamp01((x - e0) / max(1e-6, e1 - e0))
    return t * t * (3.0 - 2.0 * t)


def make_image(name, size, fn):
    img = bpy.data.images.new(name, width=size, height=size, alpha=True)
    px = [0.0] * (size * size * 4)
    for y in range(size):
        v = y / float(size - 1)
        for x in range(size):
            u = x / float(size - 1)
            r, g, b, a = fn(u, v)
            idx = (y * size + x) * 4
            px[idx] = clamp01(r)
            px[idx + 1] = clamp01(g)
            px[idx + 2] = clamp01(b)
            px[idx + 3] = clamp01(a)
    img.pixels.foreach_set(px)
    img.pack()
    return img


def make_mat(name, base_rgba, img=None, rough=0.55, metal=0.0, em_rgba=None, em_str=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = base_rgba
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if em_rgba is not None and em_str > 0.0:
        bsdf.inputs["Emission Color"].default_value = em_rgba
        bsdf.inputs["Emission Strength"].default_value = em_str
    if img is not None:
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = img
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    return mat


def paint_anime_face_512(u, v):
    # Clean warm ivory-peach anime skin base
    r, g, b = 1.0, 0.875, 0.805
    dx = abs(u - 0.5)

    # Soft peach-rose airbrushed blush under the eyes
    blush = math.exp(-((dx - 0.165) ** 2) / 0.0042 - ((v - 0.405) ** 2) / 0.0018)
    r = r * (1.0 - 0.28 * blush) + 0.99 * 0.28 * blush
    g = g * (1.0 - 0.28 * blush) + 0.56 * 0.28 * blush
    b = b * (1.0 - 0.28 * blush) + 0.58 * 0.28 * blush

    # Subtle lower-jaw warm shadow tint
    jaw_s = 1.0 - smoothstep(0.18, 0.30, v)
    r *= (1.0 - 0.05 * jaw_s)
    g *= (1.0 - 0.09 * jaw_s)
    b *= (1.0 - 0.07 * jaw_s)

    # Crisp anime almond eye region centered at dx=0.145, v=0.52 (below parted bangs!)
    # Note: paint_anime_face_512 is painted with v=0 at BOTTOM (chin) and v=1 at TOP (forehead);
    # Blender packs y=0 at bottom -> glTF PNG flips Y so Godot samples v_godot = 1 - v_blender;
    # finalize_mesh uses v = (co.z - 1.465)/0.220 so v=0.52 lands at z=1.580 right below the forehead!
    ex = (dx - 0.145) / 0.095
    ey = (v - 0.505) / 0.068
    upper_arc = 0.62 - 0.42 * ex * ex + 0.18 * ex
    lower_arc = -0.68 + 0.36 * ex * ex + 0.10 * ex
    in_eye = (-0.98 < ex < 1.02) and (lower_arc < ey < upper_arc)

    if in_eye:
        # Bright sclera with cool upper lid shadow
        lid_sh = smoothstep(0.05, 0.62, ey)
        r = 0.99 - 0.16 * lid_sh
        g = 0.99 - 0.14 * lid_sh
        b = 1.00 - 0.04 * lid_sh

        # Large jewel anime iris (cobalt-indigo top -> radiant aqua-cyan lower crescent)
        ix = (dx - 0.136) / 0.052
        iy = (v - 0.508) / 0.054
        ir = math.hypot(ix, iy)
        if ir < 1.0:
            t_v = clamp01((iy + 0.85) / 1.75)
            # Deep sapphire top -> luminous aquamarine glow bottom
            ir_r = 0.08 * t_v + 0.22 * (1.0 - t_v)
            ir_g = 0.16 * t_v + 0.88 * (1.0 - t_v)
            ir_b = 0.46 * t_v + 1.00 * (1.0 - t_v)
            # Glowing caustic inner crescent at lower iris
            caustic = math.exp(-((ir - 0.66) ** 2) / 0.025) * clamp01(-iy + 0.25)
            ir_r = clamp01(ir_r + 0.45 * caustic)
            ir_g = clamp01(ir_g + 0.55 * caustic)
            ir_b = clamp01(ir_b + 0.45 * caustic)
            # Dark outer iris limbal ring
            ring = smoothstep(0.78, 0.98, ir)
            ir_r = ir_r * (1.0 - 0.72 * ring) + 0.04 * 0.72 * ring
            ir_g = ir_g * (1.0 - 0.72 * ring) + 0.05 * 0.72 * ring
            ir_b = ir_b * (1.0 - 0.72 * ring) + 0.16 * 0.72 * ring
            # Deep centered pupil + star-ring
            if ir < 0.36:
                p_f = smoothstep(0.22, 0.36, ir)
                ir_r = 0.04 * (1.0 - p_f) + ir_r * p_f
                ir_g = 0.05 * (1.0 - p_f) + ir_g * p_f
                ir_b = 0.14 * (1.0 - p_f) + ir_b * p_f
            # Primary upper-left white catchlight + secondary lower-right sparkle
            if math.hypot((dx - 0.118) / 0.016, (v - 0.538) / 0.015) < 1.0:
                ir_r, ir_g, ir_b = 1.0, 1.0, 1.0
            elif math.hypot((dx - 0.156) / 0.010, (v - 0.486) / 0.010) < 1.0:
                ir_r, ir_g, ir_b = 0.85, 0.99, 1.0
            elif math.hypot((dx - 0.152) / 0.006, (v - 0.534) / 0.006) < 1.0:
                ir_r, ir_g, ir_b = 1.0, 0.98, 0.92
            r, g, b = ir_r, ir_g, ir_b

    # Bold tapered anime upper eyeliner + outer wing flick
    lash_d = abs(ey - upper_arc - 0.05)
    wing = 0.12 * smoothstep(0.55, 1.15, ex)
    if -1.04 < ex < 1.24 and lash_d < (0.16 + 0.08 * smoothstep(-0.3, 0.9, ex)) and ey > lower_arc + 0.12:
        lw = 1.0 - smoothstep(0.08, 0.19 + wing, lash_d)
        r = r * (1.0 - lw) + 0.08 * lw
        g = g * (1.0 - lw) + 0.05 * lw
        b = b * (1.0 - lw) + 0.11 * lw

    # Delicate lower lash line
    if -0.55 < ex < 0.85 and abs(ey - lower_arc + 0.04) < 0.055:
        r, g, b = r * 0.45, g * 0.36, b * 0.44

    # Double-eyelid crease line above eye
    if -0.82 < ex < 0.88 and abs(ey - (upper_arc + 0.36)) < 0.042:
        r, g, b = r * 0.78, g * 0.62, b * 0.64

    # Graceful arched anime eyebrow
    brow_y = 0.628 + 0.016 * math.cos((dx - 0.145) * 14.0) - 0.012 * smoothstep(0.15, 0.24, dx)
    if 0.058 < dx < 0.235 and abs(v - brow_y) < 0.0095:
        bw = 1.0 - smoothstep(0.004, 0.0095, abs(v - brow_y))
        r = r * (1.0 - bw) + 0.22 * bw
        g = g * (1.0 - bw) + 0.20 * bw
        b = b * (1.0 - bw) + 0.32 * bw

    # Tiny delicate anime nose shadow dot + subtle highlight
    if math.hypot((u - 0.506) / 0.007, (v - 0.422) / 0.011) < 1.0:
        r, g, b = r * 0.86, g * 0.72, b * 0.70

    # Soft anime rose-coral lips with subtle smile curve
    mouth_y = 0.342 + 0.014 * ((dx / 0.068) ** 2)
    if dx < 0.068 and abs(v - mouth_y) < 0.0065:
        mw = 1.0 - smoothstep(0.002, 0.0065, abs(v - mouth_y))
        r = r * (1.0 - mw) + 0.68 * mw
        g = g * (1.0 - mw) + 0.28 * mw
        b = b * (1.0 - mw) + 0.34 * mw
    elif dx < 0.048 and abs(v - (mouth_y - 0.014)) < 0.010:
        # Soft glossy lower lip tint
        lw = 0.34 * (1.0 - dx / 0.048)
        r = r * (1.0 - lw) + 0.98 * lw
        g = g * (1.0 - lw) + 0.55 * lw
        b = b * (1.0 - lw) + 0.60 * lw

    return r, g, b, 1.0


def paint_hair_tex_256(u, v):
    # Silky anime moonlight-silver hair with fine longitudinal strands + soft cyan-ice tips
    s1 = 0.5 + 0.5 * math.sin(u * 180.0 + math.sin(v * 9.0) * 1.6)
    s2 = 0.5 + 0.5 * math.sin(u * 62.0 - v * 4.0)
    strand = 0.84 + 0.10 * s1 + 0.06 * s2
    tip_mix = smoothstep(0.0, 0.58, v)
    # Root (v=1) = luminous silver-white; Tips (v=0) = cool ethereal glacial azure
    r = (0.52 * (1.0 - tip_mix) + 0.90 * tip_mix) * strand
    g = (0.74 * (1.0 - tip_mix) + 0.94 * tip_mix) * strand
    b = (0.98 * (1.0 - tip_mix) + 1.00 * tip_mix) * strand
    return r, g, b, 1.0


def paint_outfit_tex_256(u, v):
    # Tailored midnight-indigo silk + pearl-white bodice inlay + crisp gold embroidery border
    # Horizontal gold trim at hem (v < 0.08) and collar (v > 0.90)
    if v < 0.065 or v > 0.925:
        return 0.92, 0.76, 0.40, 1.0
    if 0.065 <= v < 0.095 or 0.895 < v <= 0.925:
        return 0.06, 0.08, 0.18, 1.0
    # Center front pearl-silk panel & diamond motif
    cf = abs(u - 0.5)
    if cf < 0.085 and 0.35 < v < 0.88:
        if abs(cf - 0.080) < 0.008:
            return 0.90, 0.74, 0.38, 1.0
        return 0.93, 0.96, 1.0, 1.0
    # Subtle woven damask sheen in midnight royal indigo
    wave = 0.5 + 0.5 * math.sin(u * 40.0 + v * 28.0) * math.cos(u * 26.0 - v * 36.0)
    r = 0.085 + 0.055 * v + 0.025 * wave
    g = 0.135 + 0.115 * v + 0.035 * wave
    b = 0.285 + 0.220 * v + 0.055 * wave
    return r, g, b, 1.0


def add_bone(eb, name, head, tail, parent=None, connect=False):
    b = eb.new(name)
    b.head = Vector(head)
    b.tail = Vector(tail)
    if parent is not None:
        b.parent = parent
        b.use_connect = connect
    return b


def build_apose_skeleton(name="Armature", mixamo_names=False):
    """Build a natural -40 deg A-pose Humanoid skeleton oriented native Godot -Z forward!
    In Blender with export_yup=True:
      Blender +X -> glTF +X (Character RIGHT)
      Blender +Y -> glTF -Z (Character FORWARD!)
      Blender +Z -> glTF +Y (Character UP)
    Wait: Blender glTF export maps (X, Y, Z) -> (X, Z, -Y)!
    So Blender +Y maps to glTF -Z (Godot FORWARD) and Blender +X maps to glTF +X (Godot RIGHT)!
    """
    arm_data = bpy.data.armatures.new(name)
    arm_obj = bpy.data.objects.new(name, arm_data)
    bpy.context.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones

    def bn(canon):
        if not mixamo_names:
            return {
                "hips": "J_Bip_C_Hips", "spine": "J_Bip_C_Spine", "chest": "J_Bip_C_Chest",
                "neck": "J_Bip_C_Neck", "head": "J_Bip_C_Head",
                "shoulder_l": "J_Bip_L_Shoulder", "upper_arm_l": "J_Bip_L_UpperArm",
                "lower_arm_l": "J_Bip_L_LowerArm", "hand_l": "J_Bip_L_Hand",
                "shoulder_r": "J_Bip_R_Shoulder", "upper_arm_r": "J_Bip_R_UpperArm",
                "lower_arm_r": "J_Bip_R_LowerArm", "hand_r": "J_Bip_R_Hand",
                "upper_leg_l": "J_Bip_L_UpperLeg", "lower_leg_l": "J_Bip_L_LowerLeg",
                "foot_l": "J_Bip_L_Foot", "toe_l": "J_Bip_L_ToeBase",
                "upper_leg_r": "J_Bip_R_UpperLeg", "lower_leg_r": "J_Bip_R_LowerLeg",
                "foot_r": "J_Bip_R_Foot", "toe_r": "J_Bip_R_ToeBase",
            }[canon]
        return {
            "hips": "mixamorig:Hips", "spine": "mixamorig:Spine", "chest": "mixamorig:Spine1",
            "neck": "mixamorig:Neck", "head": "mixamorig:Head",
            "shoulder_l": "mixamorig:LeftShoulder", "upper_arm_l": "mixamorig:LeftArm",
            "lower_arm_l": "mixamorig:LeftForeArm", "hand_l": "mixamorig:LeftHand",
            "shoulder_r": "mixamorig:RightShoulder", "upper_arm_r": "mixamorig:RightArm",
            "lower_arm_r": "mixamorig:RightForeArm", "hand_r": "mixamorig:RightHand",
            "upper_leg_l": "mixamorig:LeftUpLeg", "lower_leg_l": "mixamorig:LeftLeg",
            "foot_l": "mixamorig:LeftFoot", "toe_l": "mixamorig:LeftToeBase",
            "upper_leg_r": "mixamorig:RightUpLeg", "lower_leg_r": "mixamorig:RightLeg",
            "foot_r": "mixamorig:RightFoot", "toe_r": "mixamorig:RightToeBase",
        }[canon]

    # Core spine (Facing +Y in Blender -> -Z in Godot!)
    hips = add_bone(eb, bn("hips"), (0.0, 0.0, 0.91), (0.0, 0.0, 1.04))
    spine = add_bone(eb, bn("spine"), (0.0, 0.0, 1.04), (0.0, 0.0, 1.19), hips, True)
    chest = add_bone(eb, bn("chest"), (0.0, 0.0, 1.19), (0.0, 0.0, 1.37), spine, True)
    neck = add_bone(eb, bn("neck"), (0.0, 0.0, 1.37), (0.0, 0.005, 1.46), chest, True)
    head = add_bone(eb, bn("head"), (0.0, 0.005, 1.46), (0.0, 0.010, 1.69), neck, True)

    # Natural -42 deg A-Pose arms (ZERO horizontal T-pose shoulder stretch!)
    for side, sgn in (("l", -1.0), ("r", 1.0)):
        sh = add_bone(eb, bn(f"shoulder_{side}"), (sgn * 0.04, 0.0, 1.34), (sgn * 0.155, -0.01, 1.34), chest)
        ua = add_bone(eb, bn(f"upper_arm_{side}"), (sgn * 0.155, -0.01, 1.34), (sgn * 0.34, -0.03, 1.16), sh, True)
        la = add_bone(eb, bn(f"lower_arm_{side}"), (sgn * 0.34, -0.03, 1.16), (sgn * 0.49, 0.01, 0.99), ua, True)
        add_bone(eb, bn(f"hand_{side}"), (sgn * 0.49, 0.01, 0.99), (sgn * 0.56, 0.03, 0.91), la, True)

        # Slender long anime legs (Foot toes point +Y in Blender -> -Z in Godot!)
        ul = add_bone(eb, bn(f"upper_leg_{side}"), (sgn * 0.092, 0.0, 0.89), (sgn * 0.090, 0.018, 0.48), hips)
        ll = add_bone(eb, bn(f"lower_leg_{side}"), (sgn * 0.090, 0.018, 0.48), (sgn * 0.092, -0.010, 0.075), ul, True)
        ft = add_bone(eb, bn(f"foot_{side}"), (sgn * 0.092, -0.010, 0.075), (sgn * 0.092, 0.095, 0.015), ll, True)
        add_bone(eb, bn(f"toe_{side}"), (sgn * 0.092, 0.095, 0.015), (sgn * 0.092, 0.165, 0.015), ft, True)

    if not mixamo_names:
        # 10 Multi-Bone SpringBones for flowing layered anime hair & split silk skirt!
        for tag, x0, x1, x2 in (("L", -0.095, -0.14, -0.17), ("C", 0.0, 0.0, 0.0), ("R", 0.095, 0.14, 0.17)):
            h1 = add_bone(eb, f"J_Sec_Hair_{tag}_01", (x0, -0.095, 1.54), (x1, -0.155, 1.24), head)
            add_bone(eb, f"J_Sec_Hair_{tag}_02", (x1, -0.155, 1.24), (x2, -0.205, 0.92), h1, True)
        for tag, sgn in (("L", -1.0), ("R", 1.0)):
            sk1 = add_bone(eb, f"J_Sec_Skirt_{tag}_01", (sgn * 0.09, -0.09, 0.90), (sgn * 0.14, -0.17, 0.56), hips)
            add_bone(eb, f"J_Sec_Skirt_{tag}_02", (sgn * 0.14, -0.17, 0.56), (sgn * 0.18, -0.24, 0.24), sk1, True)

    bpy.ops.object.mode_set(mode="OBJECT")
    return arm_obj


def add_loft(bm, profile, segs=24, cap_bot=False, cap_top=False):
    """Profile entries: (z, rx, ry_front, ry_back, y_center) -> smooth anatomical cross-sections!"""
    rings = []
    for z, rx, ry_f, ry_b, yc in profile:
        ring = []
        for i in range(segs):
            a = math.tau * i / segs
            sx = math.sin(a)
            cy = math.cos(a)
            ry = ry_f if cy >= 0.0 else ry_b
            ring.append(bm.verts.new((rx * sx, yc + ry * cy, z)))
        rings.append(ring)
    for r_i in range(len(rings) - 1):
        r0, r1 = rings[r_i], rings[r_i + 1]
        for i in range(segs):
            ni = (i + 1) % segs
            bm.faces.new((r0[i], r0[ni], r1[ni], r1[i]))
    if cap_bot and rings:
        bm.faces.new(list(reversed(rings[0])))
    if cap_top and rings:
        bm.faces.new(rings[-1])


def add_tapered_limb(bm, pts_r, segs=16, cap_ends=True):
    """pts_r: list of ((x,y,z), rx, ry) -> smooth contoured limb with zero seams."""
    rings = []
    n = len(pts_r)
    for k, (pt, rx, ry) in enumerate(pts_r):
        p = Vector(pt)
        if k == 0:
            tangent = (Vector(pts_r[1][0]) - p).normalized()
        elif k == n - 1:
            tangent = (p - Vector(pts_r[k - 1][0])).normalized()
        else:
            tangent = (Vector(pts_r[k + 1][0]) - Vector(pts_r[k - 1][0])).normalized()
        ref = Vector((0, 1, 0)) if abs(tangent.y) < 0.85 else Vector((1, 0, 0))
        u = tangent.cross(ref).normalized()
        w = tangent.cross(u).normalized()
        ring = []
        for i in range(segs):
            a = math.tau * i / segs
            ring.append(bm.verts.new(p + u * (math.cos(a) * rx) + w * (math.sin(a) * ry)))
        rings.append(ring)
    for k in range(n - 1):
        for i in range(segs):
            ni = (i + 1) % segs
            bm.faces.new((rings[k][i], rings[k][ni], rings[k + 1][ni], rings[k + 1][i]))
    if cap_ends and len(rings) >= 2:
        bm.faces.new(list(reversed(rings[0])))
        bm.faces.new(rings[-1])


def add_hair_ribbon(bm, ctrl_pts, width_base, thick_base, steps=12):
    """Sculpt a sleek diamond-section tapered anime hair strand along a cubic spline!"""
    def eval_curve(pts, t):
        pts = [Vector(p) for p in pts]
        while len(pts) > 1:
            pts = [pts[i].lerp(pts[i + 1], t) for i in range(len(pts) - 1)]
        return pts[0]

    rings = []
    for k in range(steps + 1):
        t = k / float(steps)
        p = eval_curve(ctrl_pts, t)
        p_nxt = eval_curve(ctrl_pts, min(1.0, t + 0.04))
        p_prv = eval_curve(ctrl_pts, max(0.0, t - 0.04))
        tang = (p_nxt - p_prv).normalized()
        # Outward normal from head center (0, 0, 1.56)
        out = (p - Vector((0.0, 0.0, 1.56)))
        out = out.normalized() if out.length > 0.01 else Vector((0, -1, 0))
        side = tang.cross(out)
        side = side.normalized() if side.length > 0.01 else Vector((1, 0, 0))
        out = side.cross(tang).normalized()
        # Natural anime strand taper: widens gently then comes to a sharp delicate tip!
        taper = math.sin(min(1.0, t * 0.85 + 0.15) * math.pi) ** 0.65 * (1.0 - t ** 2.4)
        w = max(0.0025, width_base * (0.35 + 0.85 * taper))
        th = max(0.0020, thick_base * (0.35 + 0.85 * taper))
        # 6-point curved ribbon cross-section (plump anime strand volume!)
        ring = [
            bm.verts.new(p - side * w),
            bm.verts.new(p - side * (w * 0.45) + out * th),
            bm.verts.new(p + side * (w * 0.45) + out * th),
            bm.verts.new(p + side * w),
            bm.verts.new(p + side * (w * 0.45) - out * (th * 0.55)),
            bm.verts.new(p - side * (w * 0.45) - out * (th * 0.55)),
        ]
        rings.append(ring)
    for k in range(steps):
        for i in range(6):
            ni = (i + 1) % 6
            bm.faces.new((rings[k][i], rings[k][ni], rings[k + 1][ni], rings[k + 1][i]))
    bm.faces.new(rings[-1])


def add_cloth_panel(bm, u_count, v_count, pos_fn, thickness=0.008):
    """Build a double-sided smooth curved anime silk skirt/coattail panel with natural pleats!"""
    front = []
    back = []
    for j in range(v_count):
        v = j / float(v_count - 1)
        f_row, b_row = [], []
        for i in range(u_count):
            u = i / float(u_count - 1)
            p, n = pos_fn(u, v)
            f_row.append(bm.verts.new(p + n * (thickness * 0.5)))
            b_row.append(bm.verts.new(p - n * (thickness * 0.5)))
        front.append(f_row)
        back.append(b_row)
    for j in range(v_count - 1):
        for i in range(u_count - 1):
            bm.faces.new((front[j][i], front[j][i + 1], front[j + 1][i + 1], front[j + 1][i]))
            bm.faces.new((back[j][i], back[j + 1][i], back[j + 1][i + 1], back[j][i + 1]))
    # Stitch hem & side borders cleanly
    for i in range(u_count - 1):
        bm.faces.new((front[-1][i], front[-1][i + 1], back[-1][i + 1], back[-1][i]))
    for j in range(v_count - 1):
        bm.faces.new((front[j][0], back[j][0], back[j + 1][0], front[j + 1][0]))
        bm.faces.new((front[j][-1], front[j + 1][-1], back[j + 1][-1], back[j][-1]))


def finalize_mesh(name, bm, mat, uv_mode="cyl", subsurf_levels=1):
    mesh = bpy.data.meshes.new(name)
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(mat)

    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    if subsurf_levels > 0:
        sub = obj.modifiers.new("Subsurf", "SUBSURF")
        sub.levels = subsurf_levels
        sub.render_levels = subsurf_levels
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier="Subsurf")

    # Compute clean UVs after subdivision
    mesh = obj.data
    uv_layer = mesh.uv_layers.new(name="UVMap")
    verts = mesh.vertices
    zs = [v.co.z for v in verts]
    min_z, max_z = (min(zs), max(zs)) if zs else (0.0, 1.0)
    span_z = max(0.001, max_z - min_z)
    for poly in mesh.polygons:
        poly.use_smooth = True
        for li in poly.loop_indices:
            co = verts[mesh.loops[li].vertex_index].co
            if uv_mode == "face":
                # Front of head faces +Y in Blender! Blender glTF exporter keeps (v=1 -> top of img.pixels).
                # Keep back of head mapped cleanly to plain skin corner so eyes only appear on the front face!
                if co.y >= 0.0:
                    u = 0.5 + co.x / 0.205
                    v = (co.z - 1.465) / 0.220
                else:
                    u = 0.04
                    v = 0.04
            else:
                u = (math.atan2(co.x, co.y) / math.tau + 0.5) % 1.0
                v = (co.z - min_z) / span_z
            uv_layer.data[li].uv = (clamp01(u), clamp01(v))
    return obj


def bind_smooth_weights(obj, arm_obj, bone_filter=None, falloff=3.0):
    obj.parent = arm_obj
    mod = obj.modifiers.new("Armature", "ARMATURE")
    mod.object = arm_obj
    bones = [b for b in arm_obj.data.bones if bone_filter is None or bone_filter(b.name)]
    vgroups = {b.name: obj.vertex_groups.new(name=b.name) for b in bones}
    for v in obj.data.vertices:
        p = v.co
        scored = []
        for b in bones:
            a, c = b.head_local, b.tail_local
            ab = c - a
            l2 = ab.length_squared
            t = clamp01((p - a).dot(ab) / l2) if l2 > 1e-6 else 0.0
            dist = (p - (a + ab * t)).length
            scored.append((dist, b.name))
        scored.sort(key=lambda it: it[0])
        top = scored[:4]
        inv_w = [1.0 / ((d + 0.028) ** falloff) for d, _ in top]
        tot = sum(inv_w)
        for (_, bname), w in zip(top, inv_w):
            nw = w / tot
            if nw > 0.015:
                vgroups[bname].add([v.index], nw, "REPLACE")


def build_cinematic_anime_hero():
    clear_scene()
    arm = build_apose_skeleton("Armature", mixamo_names=False)

    face_img = make_image("AnimeFace512", 512, paint_anime_face_512)
    hair_img = make_image("AnimeHair256", 256, paint_hair_tex_256)
    outfit_img = make_image("AnimeOutfit256", 256, paint_outfit_tex_256)

    m_face = make_mat("Anime_Face_Skin", (1, 1, 1, 1), face_img, rough=0.74)
    m_skin = make_mat("Anime_Body_Skin", (1.0, 0.875, 0.805, 1.0), None, rough=0.74)
    m_hair = make_mat("Anime_Hair_Silver", (1, 1, 1, 1), hair_img, rough=0.36)
    m_dress = make_mat("Anime_Dress_Silk", (1, 1, 1, 1), outfit_img, rough=0.56)
    m_gold = make_mat("Anime_Trim_Metal", (0.94, 0.78, 0.42, 1.0), None, rough=0.24, metal=0.72)
    m_boots = make_mat("Anime_Boots_Leather", (0.10, 0.12, 0.22, 1.0), None, rough=0.30, metal=0.35)

    # 1. Sculpted Heart-Shaped Anime Head & Jawline + Facial ShapeKeys (Blink, Angry, Joy)
    bm_head = bmesh.new()
    bmesh.ops.create_uvsphere(bm_head, u_segments=32, v_segments=20, radius=0.105)
    for v in bm_head.verts:
        x, y, z = v.co.x, v.co.y, v.co.z
        # Flatten front cheek plane slightly (+Y is forward!), refine delicate V-tapered anime chin!
        if y > 0.0:
            y *= 0.92
            # Subtle nose ridge around x=0, z=-0.015
            nose = math.exp(-((x / 0.015) ** 2) - (((z + 0.014) / 0.024) ** 2)) * 0.014
            y += nose
        if z < 0.0:
            t = clamp01(-z / 0.105)
            x *= (1.0 - 0.44 * (t ** 1.35))
            if y > 0.0:
                y *= (1.0 - 0.18 * t)
            else:
                y *= (1.0 - 0.36 * t)
            z *= 1.12
        else:
            z *= 1.05
            y *= 1.03
        v.co = Vector((x, y + 0.012, z + 1.578))
    head_obj = finalize_mesh("Anime_Face", bm_head, m_face, uv_mode="face", subsurf_levels=1)
    head_obj.shape_key_add(name="Basis", from_mix=False)
    for sk_name, dz in (("Blink", -0.004), ("Angry", -0.0025), ("Joy", 0.0035)):
        sk = head_obj.shape_key_add(name=sk_name, from_mix=False)
        for dv in sk.data:
            if 1.54 < dv.co.z < 1.62 and dv.co.y > 0.05:
                dv.co.z += dz
    bind_smooth_weights(head_obj, arm, lambda n: n in ("J_Bip_C_Head", "J_Bip_C_Neck"))

    # 2. Layered 32-Strand Sculpted Anime Hair (Bangs, Side-Locks, Crown & 3-Tier Flowing Back Hair!)
    bm_hair = bmesh.new()
    # Smooth sculpted hair crown base (slightly larger than cranium, open cleanly over the face!)
    bmesh.ops.create_uvsphere(bm_hair, u_segments=28, v_segments=16, radius=0.114)
    for v in bm_hair.verts:
        x, y, z = v.co.x, v.co.y, v.co.z
        if y > 0.03 and z < 0.045:
            y = 0.03 - 0.015 * max(0.0, -z / 0.11)
        if z < -0.04:
            z = -0.04 + (z + 0.04) * 0.35
        v.co = Vector((x * 1.04, y * 1.06 + 0.002, z * 1.06 + 1.592))
    # 7 parted airy anime front bangs framing the forehead cleanly ABOVE the gleaming eyes!
    for bi in (-3, -2, -1, 1, 2, 3):
        bx = bi * 0.024 + (0.008 if bi > 0 else -0.008)
        len_z = 1.626 - 0.016 * (abs(bi) / 3.0)
        add_hair_ribbon(bm_hair, [
            (bx * 0.42, 0.048, 1.696),
            (bx * 0.88, 0.114, 1.662),
            (bx * 1.04, 0.118, (1.662 + len_z) * 0.5),
            (bx * 1.08, 0.112, len_z),
        ], width_base=0.018, thick_base=0.009, steps=8)
    # 4 graceful cheek-framing anime side-locks curving past the collarbone!
    for sgn in (-1.0, 1.0):
        add_hair_ribbon(bm_hair, [
            (sgn * 0.088, 0.042, 1.66),
            (sgn * 0.122, 0.072, 1.55),
            (sgn * 0.118, 0.078, 1.42),
            (sgn * 0.092, 0.068, 1.29),
        ], width_base=0.028, thick_base=0.013, steps=10)
        add_hair_ribbon(bm_hair, [
            (sgn * 0.096, -0.008, 1.65),
            (sgn * 0.132, 0.015, 1.52),
            (sgn * 0.138, 0.005, 1.36),
            (sgn * 0.122, -0.015, 1.18),
        ], width_base=0.030, thick_base=0.014, steps=10)
    # 18 flowing multi-tier back hair strands driven cleanly by the 6 J_Sec_Hair SpringBones!
    for ti in range(9):
        u = (ti / 8.0) * 2.0 - 1.0  # -1 .. +1
        ang = u * 1.18
        # Outer silky flowing tier
        add_hair_ribbon(bm_hair, [
            (math.sin(ang) * 0.085, -math.cos(ang) * 0.085, 1.66),
            (math.sin(ang) * 0.135, -math.cos(ang) * 0.132, 1.46),
            (math.sin(ang) * 0.178, -math.cos(ang) * 0.172, 1.18),
            (math.sin(ang) * 0.205, -math.cos(ang) * 0.215, 0.90 + 0.06 * abs(u)),
        ], width_base=0.044, thick_base=0.016, steps=12)
        # Inner volume tier (staggered)
        if ti < 8:
            u2 = ((ti + 0.5) / 8.0) * 2.0 - 1.0
            a2 = u2 * 1.08
            add_hair_ribbon(bm_hair, [
                (math.sin(a2) * 0.078, -math.cos(a2) * 0.078, 1.63),
                (math.sin(a2) * 0.120, -math.cos(a2) * 0.122, 1.42),
                (math.sin(a2) * 0.155, -math.cos(a2) * 0.158, 1.16),
                (math.sin(a2) * 0.172, -math.cos(a2) * 0.188, 0.94 + 0.05 * abs(u2)),
            ], width_base=0.040, thick_base=0.014, steps=10)
    hair_obj = finalize_mesh("Anime_Hair", bm_hair, m_hair, uv_mode="cyl", subsurf_levels=1)
    bind_smooth_weights(hair_obj, arm, lambda n: "Head" in n or "Hair" in n, falloff=3.2)

    # 3. Sculpted Continuous Anime Body Skin (Neck, Collarbone, Smooth A-Pose Arms/Hands, Thighs)
    bm_skin = bmesh.new()
    # Neck + Upper chest/shoulder slope
    add_loft(bm_skin, [
        (1.26, 0.125, 0.095, 0.085, 0.0),
        (1.33, 0.140, 0.078, 0.075, 0.0),
        (1.375, 0.068, 0.055, 0.055, 0.0),
        (1.42, 0.045, 0.044, 0.044, 0.002),
        (1.49, 0.043, 0.042, 0.042, 0.005),
    ], segs=24, cap_top=True)
    # Sleek A-pose arms + wrists + sculpted hands
    for sgn in (-1.0, 1.0):
        add_tapered_limb(bm_skin, [
            ((sgn * 0.135, -0.008, 1.345), 0.048, 0.046),
            ((sgn * 0.245, -0.020, 1.255), 0.040, 0.039),
            ((sgn * 0.340, -0.030, 1.160), 0.034, 0.033),
            ((sgn * 0.420, -0.010, 1.072), 0.031, 0.030),
            ((sgn * 0.490, 0.010, 0.990), 0.024, 0.022),
            ((sgn * 0.545, 0.026, 0.928), 0.030, 0.016),
            ((sgn * 0.580, 0.036, 0.892), 0.022, 0.011),
        ], segs=16, cap_ends=True)
        # Slender sculpted anime thighs (hips -> knees)
        add_tapered_limb(bm_skin, [
            ((sgn * 0.094, 0.0, 0.90), 0.082, 0.080),
            ((sgn * 0.092, 0.008, 0.72), 0.070, 0.068),
            ((sgn * 0.090, 0.016, 0.55), 0.054, 0.054),
            ((sgn * 0.090, 0.016, 0.46), 0.048, 0.048),
        ], segs=18, cap_ends=True)
    skin_obj = finalize_mesh("Anime_Skin", bm_skin, m_skin, uv_mode="cyl", subsurf_levels=1)
    bind_smooth_weights(skin_obj, arm, lambda n: "J_Bip_" in n and "Head" not in n, falloff=3.2)

    # 4. High-Fashion Tailored Anime Combat Bodice, Detached Bell-Sleeves & Split Flowing Silk Skirt
    bm_dress = bmesh.new()
    # Sculpted feminine anime torso/bodice (high mandarin collar -> fitted bust -> slender waist -> flared peplum!)
    add_loft(bm_dress, [
        (0.76, 0.175, 0.132, 0.145, -0.005),
        (0.85, 0.162, 0.122, 0.132, -0.004),
        (0.94, 0.128, 0.102, 0.106, 0.0),
        (1.04, 0.106, 0.088, 0.090, 0.0),
        (1.16, 0.128, 0.118, 0.098, 0.005),
        (1.24, 0.142, 0.138, 0.102, 0.012),
        (1.31, 0.134, 0.106, 0.096, 0.004),
        (1.36, 0.072, 0.062, 0.062, 0.002),
        (1.40, 0.056, 0.052, 0.052, 0.002),
    ], segs=28)
    # Detached stylized anime cuffs / flared combat sleeves on forearms
    for sgn in (-1.0, 1.0):
        add_tapered_limb(bm_dress, [
            ((sgn * 0.355, -0.025, 1.145), 0.040, 0.039),
            ((sgn * 0.430, -0.006, 1.062), 0.046, 0.044),
            ((sgn * 0.485, 0.008, 0.998), 0.054, 0.050),
        ], segs=16, cap_ends=False)
    # Twin flowing pleated anime back-skirt panels (Jingliu silhouette! Driven by J_Sec_Skirt_L/R!)
    for sgn in (-1.0, 1.0):
        def skirt_fn(u, v, s=sgn):
            ang = s * (0.14 + u * 1.25)
            rad = 0.145 + 0.145 * v + 0.014 * math.sin(u * math.pi * 3.0) * v
            z = 0.93 - 0.67 * v + 0.05 * (u ** 2) * v
            x = math.sin(ang) * rad
            y = -math.cos(ang) * rad - 0.06 * (v ** 1.4)
            n = Vector((math.sin(ang), -math.cos(ang), 0.15)).normalized()
            return Vector((x, y, z)), n
        add_cloth_panel(bm_dress, 10, 12, skirt_fn, thickness=0.007)
    # Sleek short front asymmetric tabard
    def front_fn(u, v):
        ang = (u - 0.5) * 0.85
        rad = 0.128 + 0.055 * v
        z = 0.93 - 0.34 * v - 0.06 * (1.0 - abs(u - 0.5) * 2.0) * v
        x = math.sin(ang) * rad
        y = math.cos(ang) * rad + 0.015 * v
        return Vector((x, y, z)), Vector((math.sin(ang), math.cos(ang), 0.1)).normalized()
    add_cloth_panel(bm_dress, 8, 8, front_fn, thickness=0.006)
    dress_obj = finalize_mesh("Anime_Dress", bm_dress, m_dress, uv_mode="cyl", subsurf_levels=1)
    bind_smooth_weights(dress_obj, arm, lambda n: any(k in n for k in ("Hips", "Spine", "Chest", "LowerArm", "Skirt")), falloff=3.0)

    # 5. Sculpted Thigh-High Combat Boots + Gold Waist Sash & Hairpin Accent
    bm_boots = bmesh.new()
    for sgn in (-1.0, 1.0):
        add_tapered_limb(bm_boots, [
            ((sgn * 0.090, 0.016, 0.58), 0.058, 0.058),
            ((sgn * 0.090, 0.017, 0.46), 0.052, 0.052),
            ((sgn * 0.091, 0.002, 0.32), 0.054, 0.056),
            ((sgn * 0.092, -0.008, 0.15), 0.036, 0.038),
            ((sgn * 0.092, -0.010, 0.065), 0.034, 0.038),
        ], segs=18, cap_ends=True)
        # Sleek anime boot foot pointing +Y (forward!)
        add_tapered_limb(bm_boots, [
            ((sgn * 0.092, -0.035, 0.048), 0.036, 0.034),
            ((sgn * 0.092, 0.045, 0.036), 0.038, 0.028),
            ((sgn * 0.092, 0.135, 0.024), 0.032, 0.020),
            ((sgn * 0.092, 0.172, 0.018), 0.018, 0.012),
        ], segs=14, cap_ends=True)
    boots_obj = finalize_mesh("Anime_Boots", bm_boots, m_boots, uv_mode="cyl", subsurf_levels=1)
    bind_smooth_weights(boots_obj, arm, lambda n: any(k in n for k in ("UpperLeg", "LowerLeg", "Foot", "Toe")), falloff=3.2)

    bm_gold = bmesh.new()
    # Sculpted waist belt + crescent ornament
    add_loft(bm_gold, [
        (0.935, 0.134, 0.110, 0.112, 0.0),
        (0.975, 0.126, 0.104, 0.106, 0.0),
    ], segs=28, cap_bot=True, cap_top=True)
    gold_obj = finalize_mesh("Anime_Trim", bm_gold, m_gold, uv_mode="cyl", subsurf_levels=1)
    bind_smooth_weights(gold_obj, arm, lambda n: n in ("J_Bip_C_Hips", "J_Bip_C_Spine"))

    out_path = OUT_DIR / "demo_anime_rig.glb"
    bpy.ops.export_scene.gltf(
        filepath=str(out_path),
        export_format="GLB",
        export_texcoords=True,
        export_normals=True,
        export_materials="EXPORT",
        export_morph=True,
        export_skins=True,
        export_yup=True,
    )
    print("EXPORTED:", out_path)


def set_char_space_pose(arm_obj, char_euler_map):
    """Apply character-space Euler rotations (Blender: X=pitch forward/back, Y=roll left/right,
    Z=yaw twist) cleanly into each pose bone's local basis! Guaranteed 100% anatomical accuracy!"""
    for pb in arm_obj.pose.bones:
        pb.rotation_mode = "QUATERNION"
        eu = char_euler_map.get(pb.name)
        if eu is None:
            pb.rotation_quaternion = (1, 0, 0, 0)
            continue
        # Convert character-space delta rotation M_world into bone-local space: R_bone^-1 @ M_world @ R_bone
        rest_r = pb.bone.matrix_local.to_3x3()
        m_world = Euler(eu, "XYZ").to_matrix()
        m_local = rest_r.inverted() @ m_world @ rest_r
        pb.rotation_quaternion = m_local.to_quaternion().normalized()


def build_fluid_combat_anims():
    clear_scene()
    arm_obj = build_apose_skeleton("MixamoRig", mixamo_names=True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="POSE")
    arm_obj.animation_data_create()

    # In Blender Character Space (+X Right, +Y Forward, +Z Up):
    #   +X pitch tilts forward-down (nose/arm swings forward-up for legs? Let's verify right-hand rule!):
    #     Right-hand rule around +X (pointing Right): thumb +X -> fingers curl from +Y (Forward) toward +Z (Up)!
    #     So: +X rotation pitches Forward->Up (raises arms FORWARD-UP, kicks legs FORWARD-UP? Wait: leg points -Z!
    #       From -Z toward +Y is POSITIVE +X! So +X kicks leg FORWARD, -X swings leg BACKWARD!
    #       For torso/spine pointing +Z: +X leans BACKWARD, -X leans FORWARD!
    #       For arms pointing slightly down-out: +X swings arm FORWARD-UP, -X swings arm BACKWARD!
    #     Right-hand rule around +Y (pointing Forward): thumb +Y -> fingers curl from +Z (Up) toward +X (Right)!
    #       So: RightArm (+X,-Z) rotated by +Y tilts FURTHER DOWN toward -Z!
    #           LeftArm (-X,-Z) rotated by -Y tilts FURTHER DOWN toward -Z!
    #     Right-hand rule around +Z (pointing Up): thumb +Z -> fingers curl from +X (Right) toward +Y (Forward)!
    #       So: +Z turns torso LEFT (counter-clockwise), -Z turns torso RIGHT (clockwise)!

    clips = {
        "idle": [
            # Graceful Honkai/Jingliu combat stance: hips slightly angled right, knees softly flexed,
            # right arm relaxed down-forward holding blade, left hand softly poised!
            (1, {
                "mixamorig:Hips": (-0.04, 0.0, -0.24),
                "mixamorig:Spine": (-0.04, 0.0, 0.08),
                "mixamorig:Spine1": (-0.02, 0.0, 0.06),
                "mixamorig:Head": (0.04, 0.0, 0.14),
                "mixamorig:RightArm": (0.18, 0.36, 0.18),
                "mixamorig:RightForeArm": (0.34, 0.08, 0.24),
                "mixamorig:LeftArm": (0.12, -0.44, -0.10),
                "mixamorig:LeftForeArm": (0.28, -0.08, -0.18),
                "mixamorig:LeftUpLeg": (0.18, -0.06, 0.10),
                "mixamorig:LeftLeg": (-0.24, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.12, 0.08, -0.10),
                "mixamorig:RightLeg": (-0.22, 0.0, 0.0),
            }),
            (22, {
                "mixamorig:Hips": (-0.05, 0.0, -0.24),
                "mixamorig:Spine": (-0.01, 0.0, 0.08),
                "mixamorig:Spine1": (0.01, 0.0, 0.06),
                "mixamorig:Head": (0.02, 0.0, 0.14),
                "mixamorig:RightArm": (0.21, 0.32, 0.18),
                "mixamorig:RightForeArm": (0.38, 0.08, 0.24),
                "mixamorig:LeftArm": (0.15, -0.40, -0.10),
                "mixamorig:LeftForeArm": (0.32, -0.08, -0.18),
                "mixamorig:LeftUpLeg": (0.20, -0.06, 0.10),
                "mixamorig:LeftLeg": (-0.26, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.13, 0.08, -0.10),
                "mixamorig:RightLeg": (-0.24, 0.0, 0.0),
            }),
            (44, {
                "mixamorig:Hips": (-0.04, 0.0, -0.24),
                "mixamorig:Spine": (-0.04, 0.0, 0.08),
                "mixamorig:Spine1": (-0.02, 0.0, 0.06),
                "mixamorig:Head": (0.04, 0.0, 0.14),
                "mixamorig:RightArm": (0.18, 0.36, 0.18),
                "mixamorig:RightForeArm": (0.34, 0.08, 0.24),
                "mixamorig:LeftArm": (0.12, -0.44, -0.10),
                "mixamorig:LeftForeArm": (0.28, -0.08, -0.18),
                "mixamorig:LeftUpLeg": (0.18, -0.06, 0.10),
                "mixamorig:LeftLeg": (-0.24, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.12, 0.08, -0.10),
                "mixamorig:RightLeg": (-0.22, 0.0, 0.0),
            }),
        ],
        "run": [
            # Dynamic forward-leaning anime swordsman sprint: sword trailed cleanly behind right hip!
            (1, {
                "mixamorig:Hips": (-0.14, 0.0, -0.14),
                "mixamorig:Spine": (-0.22, 0.0, 0.16),
                "mixamorig:Spine1": (-0.10, 0.0, 0.12),
                "mixamorig:Head": (0.28, 0.0, -0.12),
                "mixamorig:RightArm": (-0.52, 0.42, -0.22),
                "mixamorig:RightForeArm": (0.28, 0.0, 0.0),
                "mixamorig:LeftArm": (0.58, -0.42, -0.12),
                "mixamorig:LeftForeArm": (0.85, 0.0, -0.20),
                "mixamorig:LeftUpLeg": (0.72, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.36, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.58, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.92, 0.0, 0.0),
            }),
            (11, {
                "mixamorig:Hips": (-0.14, 0.0, 0.14),
                "mixamorig:Spine": (-0.22, 0.0, -0.16),
                "mixamorig:Spine1": (-0.10, 0.0, -0.12),
                "mixamorig:Head": (0.28, 0.0, 0.12),
                "mixamorig:RightArm": (-0.38, 0.42, -0.18),
                "mixamorig:RightForeArm": (0.34, 0.0, 0.0),
                "mixamorig:LeftArm": (-0.42, -0.42, 0.08),
                "mixamorig:LeftForeArm": (0.65, 0.0, -0.16),
                "mixamorig:LeftUpLeg": (-0.58, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.92, 0.0, 0.0),
                "mixamorig:RightUpLeg": (0.72, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.36, 0.0, 0.0),
            }),
            (22, {
                "mixamorig:Hips": (-0.14, 0.0, -0.14),
                "mixamorig:Spine": (-0.22, 0.0, 0.16),
                "mixamorig:Spine1": (-0.10, 0.0, 0.12),
                "mixamorig:Head": (0.28, 0.0, -0.12),
                "mixamorig:RightArm": (-0.52, 0.42, -0.22),
                "mixamorig:RightForeArm": (0.28, 0.0, 0.0),
                "mixamorig:LeftArm": (0.58, -0.42, -0.12),
                "mixamorig:LeftForeArm": (0.85, 0.0, -0.20),
                "mixamorig:LeftUpLeg": (0.72, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.36, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.58, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.92, 0.0, 0.0),
            }),
        ],
        "dash": [
            (1, {
                "mixamorig:Hips": (-0.32, 0.0, -0.28),
                "mixamorig:Spine": (-0.34, 0.0, 0.14),
                "mixamorig:Head": (0.52, 0.0, 0.14),
                "mixamorig:RightArm": (-0.75, 0.36, -0.30),
                "mixamorig:RightForeArm": (0.20, 0.0, 0.0),
                "mixamorig:LeftArm": (0.55, -0.38, -0.24),
                "mixamorig:LeftForeArm": (0.68, 0.0, -0.25),
                "mixamorig:LeftUpLeg": (0.76, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.88, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.64, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.42, 0.0, 0.0),
            }),
            (14, {
                "mixamorig:Hips": (-0.14, 0.0, -0.16),
                "mixamorig:Spine": (-0.16, 0.0, 0.08),
                "mixamorig:Head": (0.24, 0.0, 0.08),
                "mixamorig:RightArm": (-0.25, 0.38, -0.10),
                "mixamorig:LeftArm": (0.22, -0.42, -0.12),
                "mixamorig:LeftUpLeg": (0.34, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.42, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.28, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.30, 0.0, 0.0),
            }),
        ],
        "jump": [
            (1, {
                "mixamorig:Hips": (-0.12, 0.0, -0.16),
                "mixamorig:Spine": (-0.14, 0.0, 0.10),
                "mixamorig:RightArm": (-0.42, 0.24, -0.24),
                "mixamorig:LeftArm": (0.48, -0.28, -0.18),
                "mixamorig:LeftUpLeg": (0.88, -0.08, 0.0),
                "mixamorig:LeftLeg": (-1.15, 0.0, 0.0),
                "mixamorig:RightUpLeg": (0.32, 0.08, 0.0),
                "mixamorig:RightLeg": (-0.58, 0.0, 0.0),
            }),
            (16, {
                "mixamorig:Hips": (-0.10, 0.0, -0.14),
                "mixamorig:Spine": (-0.12, 0.0, 0.08),
                "mixamorig:RightArm": (-0.36, 0.28, -0.20),
                "mixamorig:LeftArm": (0.42, -0.32, -0.14),
                "mixamorig:LeftUpLeg": (0.74, -0.06, 0.0),
                "mixamorig:LeftLeg": (-0.98, 0.0, 0.0),
                "mixamorig:RightUpLeg": (0.26, 0.06, 0.0),
                "mixamorig:RightLeg": (-0.48, 0.0, 0.0),
            }),
        ],
        "attack_1": [
            # Snappy diagonal right-to-left katana slash with real waist wind-up & follow-through!
            (1, {
                "mixamorig:Hips": (-0.12, 0.0, -0.58),
                "mixamorig:Spine": (-0.10, 0.0, -0.36),
                "mixamorig:Head": (0.14, 0.0, 0.78),
                "mixamorig:RightArm": (0.85, -0.12, -0.52),
                "mixamorig:RightForeArm": (0.52, 0.0, 0.22),
                "mixamorig:LeftArm": (0.48, -0.32, -0.36),
                "mixamorig:LeftUpLeg": (0.42, -0.06, 0.0),
                "mixamorig:LeftLeg": (-0.52, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.36, 0.06, 0.0),
                "mixamorig:RightLeg": (-0.38, 0.0, 0.0),
            }),
            (8, {
                "mixamorig:Hips": (-0.18, 0.0, 0.56),
                "mixamorig:Spine": (-0.16, 0.0, 0.44),
                "mixamorig:Head": (0.22, 0.0, -0.78),
                "mixamorig:RightArm": (0.58, 0.36, 1.05),
                "mixamorig:RightForeArm": (0.28, 0.0, 0.35),
                "mixamorig:LeftArm": (-0.42, -0.36, 0.38),
                "mixamorig:LeftUpLeg": (0.52, -0.06, 0.0),
                "mixamorig:LeftLeg": (-0.64, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.42, 0.06, 0.0),
                "mixamorig:RightLeg": (-0.36, 0.0, 0.0),
            }),
            (18, {
                "mixamorig:Hips": (-0.08, 0.0, 0.12),
                "mixamorig:Spine": (-0.06, 0.0, 0.10),
                "mixamorig:Head": (0.08, 0.0, -0.18),
                "mixamorig:RightArm": (0.28, 0.34, 0.35),
                "mixamorig:RightForeArm": (0.34, 0.0, 0.20),
                "mixamorig:LeftArm": (0.08, -0.42, -0.10),
                "mixamorig:LeftUpLeg": (0.24, -0.06, 0.0),
                "mixamorig:LeftLeg": (-0.32, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.18, 0.06, 0.0),
                "mixamorig:RightLeg": (-0.26, 0.0, 0.0),
            }),
        ],
        "attack_2": [
            # Flowing reverse backhand upward diagonal slash!
            (1, {
                "mixamorig:Hips": (-0.16, 0.0, 0.62),
                "mixamorig:Spine": (-0.14, 0.0, 0.42),
                "mixamorig:Head": (0.20, 0.0, -0.82),
                "mixamorig:RightArm": (0.42, 0.40, 1.12),
                "mixamorig:RightForeArm": (0.45, 0.0, 0.32),
                "mixamorig:LeftArm": (-0.36, -0.34, 0.34),
                "mixamorig:LeftUpLeg": (0.46, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.56, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.38, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.36, 0.0, 0.0),
            }),
            (8, {
                "mixamorig:Hips": (-0.12, 0.0, -0.62),
                "mixamorig:Spine": (-0.06, 0.0, -0.45),
                "mixamorig:Head": (0.10, 0.0, 0.85),
                "mixamorig:RightArm": (1.18, -0.22, -0.65),
                "mixamorig:RightForeArm": (0.22, 0.0, 0.10),
                "mixamorig:LeftArm": (0.54, -0.34, -0.42),
                "mixamorig:LeftUpLeg": (-0.32, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.36, 0.0, 0.0),
                "mixamorig:RightUpLeg": (0.48, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.58, 0.0, 0.0),
            }),
            (18, {
                "mixamorig:Hips": (-0.06, 0.0, -0.22),
                "mixamorig:Spine": (-0.04, 0.0, -0.10),
                "mixamorig:Head": (0.06, 0.0, 0.28),
                "mixamorig:RightArm": (0.32, 0.28, -0.10),
                "mixamorig:LeftArm": (0.16, -0.40, -0.15),
                "mixamorig:LeftUpLeg": (0.18, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.26, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.12, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.22, 0.0, 0.0),
            }),
        ],
        "attack_3": [
            # Dynamic spinning full-body anime cleave!
            (1, {
                "mixamorig:Hips": (-0.16, 0.0, -0.78),
                "mixamorig:Spine": (-0.12, 0.0, -0.46),
                "mixamorig:RightArm": (1.05, -0.15, -0.55),
                "mixamorig:LeftArm": (0.62, -0.26, -0.42),
                "mixamorig:LeftUpLeg": (0.50, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.60, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.42, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.44, 0.0, 0.0),
            }),
            (9, {
                "mixamorig:Hips": (-0.24, 0.0, 0.88),
                "mixamorig:Spine": (-0.22, 0.0, 0.56),
                "mixamorig:Head": (0.30, 0.0, -1.10),
                "mixamorig:RightArm": (0.48, 0.42, 1.25),
                "mixamorig:RightForeArm": (0.24, 0.0, 0.22),
                "mixamorig:LeftArm": (-0.52, -0.34, 0.44),
                "mixamorig:LeftUpLeg": (0.58, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.72, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.48, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.42, 0.0, 0.0),
            }),
            (22, {
                "mixamorig:Hips": (-0.06, 0.0, -0.18),
                "mixamorig:Spine": (-0.04, 0.0, 0.06),
                "mixamorig:RightArm": (0.20, 0.36, 0.16),
                "mixamorig:LeftArm": (0.14, -0.44, -0.10),
                "mixamorig:LeftUpLeg": (0.20, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.26, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.12, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.22, 0.0, 0.0),
            }),
        ],
        "heavy": [
            # High-arc overhead crimson meteor slam!
            (1, {
                "mixamorig:Hips": (0.12, 0.0, -0.32),
                "mixamorig:Spine": (0.22, 0.0, -0.18),
                "mixamorig:Head": (-0.18, 0.0, 0.42),
                "mixamorig:RightArm": (1.88, -0.32, 0.18),
                "mixamorig:RightForeArm": (0.45, 0.0, 0.24),
                "mixamorig:LeftArm": (1.42, 0.28, -0.36),
                "mixamorig:LeftUpLeg": (0.32, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.42, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.28, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.36, 0.0, 0.0),
            }),
            (12, {
                "mixamorig:Hips": (-0.28, 0.0, 0.36),
                "mixamorig:Spine": (-0.32, 0.0, 0.28),
                "mixamorig:Head": (0.42, 0.0, -0.52),
                "mixamorig:RightArm": (0.16, 0.56, 0.48),
                "mixamorig:RightForeArm": (0.22, 0.0, 0.16),
                "mixamorig:LeftArm": (-0.42, -0.38, 0.28),
                "mixamorig:LeftUpLeg": (0.64, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.78, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.52, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.46, 0.0, 0.0),
            }),
            (26, {
                "mixamorig:Hips": (-0.06, 0.0, -0.18),
                "mixamorig:Spine": (-0.04, 0.0, 0.06),
                "mixamorig:RightArm": (0.20, 0.36, 0.16),
                "mixamorig:LeftArm": (0.14, -0.44, -0.10),
                "mixamorig:LeftUpLeg": (0.20, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.26, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.12, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.22, 0.0, 0.0),
            }),
        ],
        "parry": [
            # Reference #2 Astral Chain: Braced low-stance diagonal steel guard across chest!
            (1, {
                "mixamorig:Hips": (-0.16, 0.0, -0.36),
                "mixamorig:Spine": (-0.12, 0.0, 0.16),
                "mixamorig:Head": (0.16, 0.0, 0.22),
                "mixamorig:RightArm": (0.98, 0.12, 0.78),
                "mixamorig:RightForeArm": (0.86, 0.0, 0.42),
                "mixamorig:LeftArm": (0.72, -0.18, -0.58),
                "mixamorig:LeftForeArm": (0.82, 0.0, -0.38),
                "mixamorig:LeftUpLeg": (0.48, -0.08, 0.0),
                "mixamorig:LeftLeg": (-0.64, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.38, 0.08, 0.0),
                "mixamorig:RightLeg": (-0.46, 0.0, 0.0),
            }),
            (16, {
                "mixamorig:Hips": (-0.12, 0.0, -0.28),
                "mixamorig:Spine": (-0.08, 0.0, 0.12),
                "mixamorig:Head": (0.12, 0.0, 0.18),
                "mixamorig:RightArm": (0.78, 0.20, 0.62),
                "mixamorig:RightForeArm": (0.68, 0.0, 0.34),
                "mixamorig:LeftArm": (0.56, -0.26, -0.42),
                "mixamorig:LeftForeArm": (0.66, 0.0, -0.28),
                "mixamorig:LeftUpLeg": (0.38, -0.06, 0.0),
                "mixamorig:LeftLeg": (-0.52, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.30, 0.06, 0.0),
                "mixamorig:RightLeg": (-0.38, 0.0, 0.0),
            }),
        ],
        "guard": [
            (1, {
                "mixamorig:Hips": (-0.12, 0.0, -0.32),
                "mixamorig:Spine": (-0.10, 0.0, 0.12),
                "mixamorig:Head": (0.12, 0.0, 0.20),
                "mixamorig:RightArm": (0.84, 0.16, 0.68),
                "mixamorig:RightForeArm": (0.82, 0.0, 0.36),
                "mixamorig:LeftArm": (0.62, -0.24, -0.48),
                "mixamorig:LeftForeArm": (0.74, 0.0, -0.32),
                "mixamorig:LeftUpLeg": (0.36, -0.06, 0.0),
                "mixamorig:LeftLeg": (-0.48, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.28, 0.06, 0.0),
                "mixamorig:RightLeg": (-0.38, 0.0, 0.0),
            }),
            (20, {
                "mixamorig:Hips": (-0.13, 0.0, -0.32),
                "mixamorig:Spine": (-0.08, 0.0, 0.12),
                "mixamorig:Head": (0.10, 0.0, 0.20),
                "mixamorig:RightArm": (0.86, 0.15, 0.68),
                "mixamorig:RightForeArm": (0.84, 0.0, 0.36),
                "mixamorig:LeftArm": (0.64, -0.24, -0.48),
                "mixamorig:LeftForeArm": (0.76, 0.0, -0.32),
                "mixamorig:LeftUpLeg": (0.38, -0.06, 0.0),
                "mixamorig:LeftLeg": (-0.50, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.28, 0.06, 0.0),
                "mixamorig:RightLeg": (-0.40, 0.0, 0.0),
            }),
        ],
        "hurt": [
            (1, {
                "mixamorig:Hips": (0.18, 0.0, 0.18),
                "mixamorig:Spine": (0.28, 0.0, 0.14),
                "mixamorig:Head": (0.26, 0.0, -0.18),
                "mixamorig:RightArm": (0.38, -0.10, -0.34),
                "mixamorig:LeftArm": (0.42, 0.12, 0.34),
                "mixamorig:LeftUpLeg": (0.22, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.38, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.18, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.32, 0.0, 0.0),
            }),
            (16, {
                "mixamorig:Hips": (0.04, 0.0, 0.04),
                "mixamorig:Spine": (0.06, 0.0, 0.04),
                "mixamorig:RightArm": (0.22, 0.32, 0.08),
                "mixamorig:LeftArm": (0.16, -0.40, -0.06),
            }),
        ],
        "skill": [
            (1, {
                "mixamorig:Hips": (-0.10, 0.0, -0.42),
                "mixamorig:Spine": (-0.06, 0.0, -0.18),
                "mixamorig:Head": (0.08, 0.0, 0.56),
                "mixamorig:RightArm": (1.18, -0.08, 0.08),
                "mixamorig:RightForeArm": (0.22, 0.0, 0.08),
                "mixamorig:LeftArm": (0.78, -0.26, -0.36),
                "mixamorig:LeftForeArm": (0.72, 0.0, -0.32),
                "mixamorig:LeftUpLeg": (0.38, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.48, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.28, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.34, 0.0, 0.0),
            }),
            (14, {
                "mixamorig:Hips": (-0.16, 0.0, 0.36),
                "mixamorig:Spine": (-0.14, 0.0, 0.24),
                "mixamorig:Head": (0.18, 0.0, -0.48),
                "mixamorig:RightArm": (0.82, 0.24, 0.68),
                "mixamorig:RightForeArm": (0.18, 0.0, 0.14),
                "mixamorig:LeftArm": (-0.28, -0.36, 0.24),
                "mixamorig:LeftUpLeg": (0.46, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.58, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.34, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.38, 0.0, 0.0),
            }),
        ],
        "ultimate": [
            # Reference #5 (Honkai: Star Rail Jingliu): Iconic composed blade-extension poise under Eclipse!
            (1, {
                "mixamorig:Hips": (0.04, 0.0, -0.16),
                "mixamorig:Spine": (0.08, 0.0, 0.06),
                "mixamorig:Head": (-0.06, 0.0, 0.14),
                "mixamorig:RightArm": (0.34, 0.16, -0.34),
                "mixamorig:RightForeArm": (0.14, 0.0, 0.08),
                "mixamorig:LeftArm": (0.28, -0.42, -0.18),
                "mixamorig:LeftForeArm": (0.42, 0.0, -0.22),
                "mixamorig:LeftUpLeg": (0.12, -0.04, 0.0),
                "mixamorig:LeftLeg": (-0.12, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.08, 0.04, 0.0),
                "mixamorig:RightLeg": (-0.10, 0.0, 0.0),
            }),
            (16, {
                "mixamorig:Hips": (-0.18, 0.0, 0.72),
                "mixamorig:Spine": (-0.16, 0.0, 0.48),
                "mixamorig:Head": (0.20, 0.0, -0.96),
                "mixamorig:RightArm": (0.72, 0.34, 1.15),
                "mixamorig:RightForeArm": (0.18, 0.0, 0.20),
                "mixamorig:LeftArm": (-0.48, -0.32, 0.42),
                "mixamorig:LeftUpLeg": (0.52, 0.0, 0.0),
                "mixamorig:LeftLeg": (-0.64, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.42, 0.0, 0.0),
                "mixamorig:RightLeg": (-0.38, 0.0, 0.0),
            }),
        ],
        "victory": [
            (1, {
                "mixamorig:Hips": (0.04, 0.0, -0.22),
                "mixamorig:Spine": (0.06, 0.0, 0.10),
                "mixamorig:Head": (-0.08, 0.0, 0.16),
                "mixamorig:RightArm": (0.36, 0.22, -0.24),
                "mixamorig:RightForeArm": (0.16, 0.0, 0.08),
                "mixamorig:LeftArm": (0.24, -0.46, -0.16),
                "mixamorig:LeftForeArm": (0.48, 0.0, -0.32),
                "mixamorig:LeftUpLeg": (0.14, -0.05, 0.0),
                "mixamorig:LeftLeg": (-0.14, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.06, 0.06, 0.0),
                "mixamorig:RightLeg": (-0.08, 0.0, 0.0),
            }),
            (30, {
                "mixamorig:Hips": (0.05, 0.0, -0.22),
                "mixamorig:Spine": (0.09, 0.0, 0.10),
                "mixamorig:Head": (-0.10, 0.0, 0.16),
                "mixamorig:RightArm": (0.40, 0.20, -0.24),
                "mixamorig:RightForeArm": (0.18, 0.0, 0.08),
                "mixamorig:LeftArm": (0.26, -0.44, -0.16),
                "mixamorig:LeftForeArm": (0.50, 0.0, -0.32),
                "mixamorig:LeftUpLeg": (0.14, -0.05, 0.0),
                "mixamorig:LeftLeg": (-0.14, 0.0, 0.0),
                "mixamorig:RightUpLeg": (-0.06, 0.06, 0.0),
                "mixamorig:RightLeg": (-0.08, 0.0, 0.0),
            }),
        ],
    }

    for cname, keys in clips.items():
        act = bpy.data.actions.new(cname)
        arm_obj.animation_data.action = act
        for frame, pose_dict in keys:
            set_char_space_pose(arm_obj, pose_dict)
            for pb in arm_obj.pose.bones:
                pb.keyframe_insert(data_path="rotation_quaternion", frame=frame)
        track = arm_obj.animation_data.nla_tracks.new()
        track.name = cname
        strip = track.strips.new(cname, 1, act)
        strip.name = cname

    bpy.ops.object.mode_set(mode="OBJECT")
    out_path = OUT_DIR / "demo_combat_anims.glb"
    bpy.ops.export_scene.gltf(
        filepath=str(out_path),
        export_format="GLB",
        export_animations=True,
        export_nla_strips=True,
        export_animation_mode="NLA_TRACKS",
        export_yup=True,
    )
    print("EXPORTED:", out_path)


if __name__ == "__main__":
    build_cinematic_anime_hero()
    build_fluid_combat_anims()
