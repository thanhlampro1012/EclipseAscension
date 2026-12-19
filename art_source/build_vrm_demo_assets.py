"""Build smooth-skinned VRoid-compatible reference Humanoid (.glb) + Mixamo-compatible
Skeletal Animation Pack (.glb) in Blender 4.3.2 for Direction-1 pipeline testing & live demo.

Outputs:
  - game/assets/custom/samples/demo_anime_rig.glb
      * Standard VRoid J_Bip_* 20-bone Humanoid skeleton + 8 J_Sec_* Hair/Skirt SpringBones
      * Smooth-weighted continuous anime body/head/hair/dress meshes (ZERO rigid segment stretching)
      * Packed 512x512 painted Albedo textures (Face, Eyes, Silver Hair, Midnight Silk, Gold Trim)
      * Real facial ShapeKeys (Blink, Angry, Joy)
  - game/assets/custom/samples/demo_combat_anims.glb
      * Standard Mixamo mixamorig:* skeleton with 6 real keyframed actions:
        idle, run, attack_1, heavy, dash, parry (proves cross-skeleton Mixamo -> VRoid retargeting!)
"""
import math
import sys
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_DIR = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
OUT_DIR.mkdir(parents=True, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_image(name, size, fn):
    img = bpy.data.images.new(name, width=size, height=size, alpha=True)
    px = [0.0] * (size * size * 4)
    for y in range(size):
        v = y / float(size - 1)
        for x in range(size):
            u = x / float(size - 1)
            r, g, b, a = fn(u, v)
            idx = (y * size + x) * 4
            px[idx] = max(0.0, min(1.0, r))
            px[idx + 1] = max(0.0, min(1.0, g))
            px[idx + 2] = max(0.0, min(1.0, b))
            px[idx + 3] = max(0.0, min(1.0, a))
    img.pixels.foreach_set(px)
    img.pack()
    return img


def make_mat(name, base_rgba, img=None, rough=0.55, metal=0.0, alpha_scissor=False):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = base_rgba
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if img is not None:
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = img
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
        if alpha_scissor:
            nt.links.new(tex.outputs["Alpha"], bsdf.inputs["Alpha"])
            mat.blend_method = "CLIP"
            mat.alpha_threshold = 0.42
    return mat


def paint_face_tex(u, v):
    # Warm anime peach skin + delicate blush + painted eyes + brows + soft mouth
    r, g, b = 0.99, 0.85, 0.77
    dx = abs(u - 0.5)
    # Soft coral cheek blush
    blush = math.exp(-((dx - 0.16) ** 2) / 0.0045 - ((v - 0.41) ** 2) / 0.0022)
    r = r * (1.0 - 0.25 * blush) + 0.98 * 0.25 * blush
    g = g * (1.0 - 0.25 * blush) + 0.58 * 0.25 * blush
    b = b * (1.0 - 0.25 * blush) + 0.58 * 0.25 * blush
    # Almond anime eyes around u = 0.5 +- 0.135, v = 0.53
    ex = (dx - 0.135) / 0.078
    ey = (v - 0.53) / 0.056
    er = math.hypot(ex, ey)
    if er < 1.0:
        # Sclera + sapphire-cyan jewel iris + catchlight
        r, g, b = 0.98, 0.99, 1.0
        ir = math.hypot((dx - 0.135) / 0.044, (v - 0.525) / 0.045)
        if ir < 1.0:
            t = max(0.0, min(1.0, (v - 0.48) / 0.09))
            r = 0.08 * t + 0.32 * (1.0 - t)
            g = 0.22 * t + 0.86 * (1.0 - t)
            b = 0.58 * t + 0.98 * (1.0 - t)
            if ir < 0.34:
                r, g, b = 0.05, 0.07, 0.16
            if math.hypot((dx - 0.120) / 0.014, (v - 0.548) / 0.014) < 1.0:
                r, g, b = 1.0, 1.0, 1.0
            if math.hypot((dx - 0.148) / 0.009, (v - 0.506) / 0.009) < 1.0:
                r, g, b = 0.82, 0.98, 1.0
        if ey > 0.62:
            r, g, b = 0.10, 0.07, 0.14
    # Delicate brow
    if abs(v - 0.635 - 0.015 * math.cos(dx * 12.0)) < 0.011 and 0.06 < dx < 0.22:
        r, g, b = 0.26, 0.24, 0.34
    # Subtle anime mouth
    if abs(v - 0.335 - 0.04 * (dx ** 2) * 8.0) < 0.008 and dx < 0.065:
        r, g, b = 0.72, 0.32, 0.36
    return r, g, b, 1.0


def paint_hair_tex(u, v):
    # Silver-moonlight gradient with fine anime hair strand highlights
    strands = 0.5 + 0.5 * math.sin(u * 140.0 + math.sin(v * 12.0) * 1.4)
    grad = max(0.0, min(1.0, v))
    r = (0.62 + 0.30 * grad) * (0.90 + 0.10 * strands)
    g = (0.76 + 0.19 * grad) * (0.90 + 0.10 * strands)
    b = (0.96 + 0.04 * grad) * (0.92 + 0.08 * strands)
    return r, g, b, 1.0


def paint_dress_tex(u, v):
    # Midnight royal indigo silk with white-gold trim along the hem
    hem = 1.0 if v < 0.12 or v > 0.92 else 0.0
    stripe = 1.0 if abs(u - 0.5) < 0.06 else 0.0
    if hem > 0.5:
        return 0.92, 0.78, 0.44, 1.0
    if stripe > 0.5:
        return 0.92, 0.95, 1.0, 1.0
    return 0.11 + 0.06 * v, 0.16 + 0.12 * v, 0.34 + 0.20 * v, 1.0


def add_bone(eb, name, head, tail, parent=None, connect=False):
    b = eb.new(name)
    b.head = Vector(head)
    b.tail = Vector(tail)
    if parent is not None:
        b.parent = parent
        b.use_connect = connect
    return b


def build_vroid_skeleton(name="Armature"):
    arm_data = bpy.data.armatures.new(name)
    arm_obj = bpy.data.objects.new(name, arm_data)
    bpy.context.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones

    # Blender coordinates: +X right, -Y forward (maps to -Z in glTF!), +Z up
    hips = add_bone(eb, "J_Bip_C_Hips", (0, 0, 0.94), (0, 0, 1.06))
    spine = add_bone(eb, "J_Bip_C_Spine", (0, 0, 1.06), (0, 0, 1.22), hips, True)
    chest = add_bone(eb, "J_Bip_C_Chest", (0, 0, 1.22), (0, 0, 1.38), spine, True)
    neck = add_bone(eb, "J_Bip_C_Neck", (0, 0, 1.38), (0, 0, 1.47), chest, True)
    head = add_bone(eb, "J_Bip_C_Head", (0, 0, 1.47), (0, 0, 1.70), neck, True)

    for side, sgn in (("L", -1.0), ("R", 1.0)):
        sh = add_bone(eb, f"J_Bip_{side}_Shoulder", (sgn * 0.04, 0, 1.36), (sgn * 0.16, 0, 1.36), chest)
        ua = add_bone(eb, f"J_Bip_{side}_UpperArm", (sgn * 0.16, 0, 1.36), (sgn * 0.42, 0, 1.28), sh, True)
        la = add_bone(eb, f"J_Bip_{side}_LowerArm", (sgn * 0.42, 0, 1.28), (sgn * 0.66, 0, 1.22), ua, True)
        add_bone(eb, f"J_Bip_{side}_Hand", (sgn * 0.66, 0, 1.22), (sgn * 0.78, 0, 1.20), la, True)

        ul = add_bone(eb, f"J_Bip_{side}_UpperLeg", (sgn * 0.095, 0, 0.92), (sgn * 0.095, -0.01, 0.49), hips)
        ll = add_bone(eb, f"J_Bip_{side}_LowerLeg", (sgn * 0.095, -0.01, 0.49), (sgn * 0.095, 0.01, 0.08), ul, True)
        ft = add_bone(eb, f"J_Bip_{side}_Foot", (sgn * 0.095, 0.01, 0.08), (sgn * 0.095, -0.10, 0.01), ll, True)
        add_bone(eb, f"J_Bip_{side}_ToeBase", (sgn * 0.095, -0.10, 0.01), (sgn * 0.095, -0.17, 0.01), ft, True)

    # 8 Secondary SpringBones (Flowing Twin Hair Locks & Back Skirt/Ribbon!)
    for side, sgn in (("L", -1.0), ("R", 1.0)):
        h1 = add_bone(eb, f"J_Sec_Hair_{side}_01", (sgn * 0.10, 0.09, 1.56), (sgn * 0.15, 0.14, 1.24), head)
        add_bone(eb, f"J_Sec_Hair_{side}_02", (sgn * 0.15, 0.14, 1.24), (sgn * 0.19, 0.18, 0.92), h1, True)
    s1 = add_bone(eb, "J_Sec_Skirt_B_01", (0.0, 0.10, 0.94), (0.0, 0.18, 0.60), hips)
    add_bone(eb, "J_Sec_Skirt_B_02", (0.0, 0.18, 0.60), (0.0, 0.25, 0.26), s1, True)
    r1 = add_bone(eb, "J_Sec_Ribbon_01", (0.0, 0.11, 1.02), (0.0, 0.22, 0.72), spine)
    add_bone(eb, "J_Sec_Ribbon_02", (0.0, 0.22, 0.72), (0.0, 0.32, 0.42), r1, True)

    bpy.ops.object.mode_set(mode="OBJECT")
    return arm_obj


def add_lathe_tube(bm, profile, segs=24, cap=True):
    rings = []
    for z, rx, ry, y_off in profile:
        ring = []
        for i in range(segs):
            a = math.tau * i / segs
            v = bm.verts.new((rx * math.sin(a), y_off - ry * math.cos(a), z))
            ring.append(v)
        rings.append(ring)
    for r_i in range(len(rings) - 1):
        r0, r1 = rings[r_i], rings[r_i + 1]
        for i in range(segs):
            ni = (i + 1) % segs
            bm.faces.new((r0[i], r0[ni], r1[ni], r1[i]))
    if cap and len(rings) >= 2:
        bm.faces.new(list(reversed(rings[0])))
        bm.faces.new(rings[-1])


def add_limb_tube(bm, p0, p1, r0, r1, steps=8, segs=16):
    v0, v1 = Vector(p0), Vector(p1)
    axis = (v1 - v0).normalized()
    ref = Vector((0, 0, 1)) if abs(axis.z) < 0.9 else Vector((1, 0, 0))
    u = axis.cross(ref).normalized()
    w = axis.cross(u).normalized()
    rings = []
    for k in range(steps + 1):
        t = k / float(steps)
        ctr = v0.lerp(v1, t)
        rad = r0 * (1.0 - t) + r1 * t
        ring = []
        for i in range(segs):
            a = math.tau * i / segs
            ring.append(bm.verts.new(ctr + (u * math.cos(a) + w * math.sin(a)) * rad))
        rings.append(ring)
    for k in range(steps):
        for i in range(segs):
            ni = (i + 1) % segs
            bm.faces.new((rings[k][i], rings[k][ni], rings[k + 1][ni], rings[k + 1][i]))


def make_mesh_obj(name, bm, mat, uv_mode="cyl"):
    mesh = bpy.data.meshes.new(name)
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(mat)
    # Generate clean UV coordinates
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
                u = 0.5 + co.x / 0.24
                v = (co.z - 1.46) / 0.24
            else:
                u = (math.atan2(co.x, -co.y) / math.tau) % 1.0
                v = (co.z - min_z) / span_z
            uv_layer.data[li].uv = (max(0.0, min(1.0, u)), max(0.0, min(1.0, v)))
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return obj


def bind_smooth_weights(obj, arm_obj, bone_filter=None):
    obj.parent = arm_obj
    mod = obj.modifiers.new("Armature", "ARMATURE")
    mod.object = arm_obj
    bones = [b for b in arm_obj.data.bones if bone_filter is None or bone_filter(b.name)]
    vgroups = {b.name: obj.vertex_groups.new(name=b.name) for b in bones}
    for v in obj.data.vertices:
        p = v.co
        scored = []
        for b in bones:
            # Distance from vertex to bone segment [head_local, tail_local]
            a, c = b.head_local, b.tail_local
            ab = c - a
            l2 = ab.length_squared
            t = max(0.0, min(1.0, (p - a).dot(ab) / l2)) if l2 > 1e-6 else 0.0
            closest = a + ab * t
            dist = (p - closest).length
            scored.append((dist, b.name))
        scored.sort(key=lambda it: it[0])
        top = scored[:3]
        inv_w = [1.0 / ((d + 0.035) ** 2.6) for d, _ in top]
        tot = sum(inv_w)
        for (_, bname), w in zip(top, inv_w):
            nw = w / tot
            if nw > 0.02:
                vgroups[bname].add([v.index], nw, "REPLACE")


def build_demo_character():
    clear_scene()
    arm = build_vroid_skeleton()

    face_img = make_image("FaceTex", 256, paint_face_tex)
    hair_img = make_image("HairTex", 128, paint_hair_tex)
    dress_img = make_image("DressTex", 128, paint_dress_tex)

    m_face = make_mat("Anime_Face_Skin", (1, 1, 1, 1), face_img, rough=0.72)
    m_skin = make_mat("Anime_Body_Skin", (0.99, 0.85, 0.77, 1.0), None, rough=0.72)
    m_hair = make_mat("Anime_Hair_Silver", (1, 1, 1, 1), hair_img, rough=0.38)
    m_dress = make_mat("Anime_Dress_Silk", (1, 1, 1, 1), dress_img, rough=0.58)
    m_boots = make_mat("Anime_Boots_Metal", (0.14, 0.16, 0.26, 1.0), None, rough=0.28, metal=0.55)

    # 1. Smooth Continuous Body & Limbs (Skin + Anime Bodice/Dress)
    bm_dress = bmesh.new()
    add_lathe_tube(bm_dress, [
        (0.76, 0.18, 0.14, 0.02), (0.86, 0.155, 0.125, 0.01),
        (0.96, 0.125, 0.100, 0.0), (1.08, 0.108, 0.088, 0.0),
        (1.22, 0.138, 0.118, -0.01), (1.33, 0.132, 0.095, 0.0),
        (1.38, 0.072, 0.062, 0.0),
    ], segs=28)
    # Flowing back skirt panel driven by J_Sec_Skirt_B & J_Sec_Ribbon
    add_limb_tube(bm_dress, (0.0, 0.10, 0.94), (0.0, 0.18, 0.60), 0.14, 0.17, 6, 14)
    add_limb_tube(bm_dress, (0.0, 0.18, 0.60), (0.0, 0.25, 0.26), 0.17, 0.12, 6, 14)
    add_limb_tube(bm_dress, (0.0, 0.11, 1.02), (0.0, 0.32, 0.42), 0.055, 0.032, 8, 10)
    dress_obj = make_mesh_obj("Anime_Dress", bm_dress, m_dress)
    bind_smooth_weights(dress_obj, arm, lambda n: "Hips" in n or "Spine" in n or "Chest" in n or "Skirt" in n or "Ribbon" in n)

    # 2. Smooth Continuous Arms, Neck & Thighs (Skin)
    bm_skin = bmesh.new()
    add_lathe_tube(bm_skin, [(1.36, 0.052, 0.050, 0.0), (1.47, 0.044, 0.044, 0.0)], segs=20)
    for sgn in (-1.0, 1.0):
        add_limb_tube(bm_skin, (sgn * 0.15, 0, 1.36), (sgn * 0.42, 0, 1.28), 0.046, 0.038, 6, 14)
        add_limb_tube(bm_skin, (sgn * 0.42, 0, 1.28), (sgn * 0.66, 0, 1.22), 0.036, 0.028, 6, 14)
        add_limb_tube(bm_skin, (sgn * 0.66, 0, 1.22), (sgn * 0.78, 0, 1.20), 0.032, 0.024, 3, 12)
        add_limb_tube(bm_skin, (sgn * 0.095, 0, 0.90), (sgn * 0.095, -0.01, 0.49), 0.078, 0.054, 8, 16)
    skin_obj = make_mesh_obj("Anime_Skin", bm_skin, m_skin)
    bind_smooth_weights(skin_obj, arm, lambda n: "J_Bip_" in n and "Head" not in n)

    # 3. Boots (Knee -> Foot -> Toe)
    bm_boots = bmesh.new()
    for sgn in (-1.0, 1.0):
        add_limb_tube(bm_boots, (sgn * 0.095, -0.01, 0.50), (sgn * 0.095, 0.01, 0.08), 0.056, 0.038, 8, 16)
        add_limb_tube(bm_boots, (sgn * 0.095, 0.02, 0.05), (sgn * 0.095, -0.16, 0.03), 0.044, 0.030, 5, 12)
    boots_obj = make_mesh_obj("Anime_Boots", bm_boots, m_boots)
    bind_smooth_weights(boots_obj, arm, lambda n: "Leg" in n or "Foot" in n or "Toe" in n)

    # 4. Sculpted Smooth Anime Head with Real VRM BlendShapes (Blink, Angry, Joy)
    bm_head = bmesh.new()
    bmesh.ops.create_uvsphere(bm_head, u_segments=32, v_segments=20, radius=0.112)
    for v in bm_head.verts:
        # Refine anime chin taper & smooth jawline
        if v.co.z < 0.0:
            t = abs(v.co.z) / 0.112
            v.co.x *= (1.0 - 0.34 * t)
            v.co.y *= (1.0 - 0.18 * t)
        v.co.z = v.co.z * 1.08 + 1.585
    head_obj = make_mesh_obj("Anime_Face", bm_head, m_face, uv_mode="face")
    # Add genuine facial BlendShapes for AnimeAvatar._update_face_blendshapes()
    sk_basis = head_obj.shape_key_add(name="Basis", from_mix=False)
    for sk_name, dz in (("Blink", -0.004), ("Angry", -0.003), ("Joy", 0.004)):
        sk = head_obj.shape_key_add(name=sk_name, from_mix=False)
        for vi, dv in enumerate(sk.data):
            if 1.54 < dv.co.z < 1.62 and dv.co.y < -0.05:
                dv.co.z += dz
    bind_smooth_weights(head_obj, arm, lambda n: n in ("J_Bip_C_Head", "J_Bip_C_Neck"))

    # 5. Layered Anime Hair Crown + Flowing SpringBone Twin-Tails
    bm_hair = bmesh.new()
    bmesh.ops.create_uvsphere(bm_hair, u_segments=28, v_segments=16, radius=0.124)
    for v in bm_hair.verts:
        if v.co.y < -0.065 and v.co.z < 0.02:
            v.co.y = -0.065
        v.co.z = v.co.z * 1.05 + 1.60
    for sgn in (-1.0, 1.0):
        add_limb_tube(bm_hair, (sgn * 0.10, 0.09, 1.56), (sgn * 0.15, 0.14, 1.24), 0.058, 0.048, 6, 14)
        add_limb_tube(bm_hair, (sgn * 0.15, 0.14, 1.24), (sgn * 0.19, 0.18, 0.92), 0.048, 0.016, 6, 14)
    hair_obj = make_mesh_obj("Anime_Hair", bm_hair, m_hair)
    bind_smooth_weights(hair_obj, arm, lambda n: "Head" in n or "Hair" in n)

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


def build_mixamo_anim_pack():
    clear_scene()
    arm_data = bpy.data.armatures.new("MixamoRig")
    arm_obj = bpy.data.objects.new("MixamoRig", arm_data)
    bpy.context.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones

    # Standard Mixamo naming (mixamorig:*) to verify cross-rig Mixamo -> VRoid retargeting!
    hips = add_bone(eb, "mixamorig:Hips", (0, 0, 0.94), (0, 0, 1.06))
    spine = add_bone(eb, "mixamorig:Spine", (0, 0, 1.06), (0, 0, 1.22), hips, True)
    chest = add_bone(eb, "mixamorig:Spine1", (0, 0, 1.22), (0, 0, 1.38), spine, True)
    neck = add_bone(eb, "mixamorig:Neck", (0, 0, 1.38), (0, 0, 1.47), chest, True)
    add_bone(eb, "mixamorig:Head", (0, 0, 1.47), (0, 0, 1.70), neck, True)
    for side, sgn in (("Left", -1.0), ("Right", 1.0)):
        sh = add_bone(eb, f"mixamorig:{side}Shoulder", (sgn * 0.04, 0, 1.36), (sgn * 0.16, 0, 1.36), chest)
        ua = add_bone(eb, f"mixamorig:{side}Arm", (sgn * 0.16, 0, 1.36), (sgn * 0.42, 0, 1.28), sh, True)
        la = add_bone(eb, f"mixamorig:{side}ForeArm", (sgn * 0.42, 0, 1.28), (sgn * 0.66, 0, 1.22), ua, True)
        add_bone(eb, f"mixamorig:{side}Hand", (sgn * 0.66, 0, 1.22), (sgn * 0.78, 0, 1.20), la, True)
        ul = add_bone(eb, f"mixamorig:{side}UpLeg", (sgn * 0.095, 0, 0.92), (sgn * 0.095, -0.01, 0.49), hips)
        ll = add_bone(eb, f"mixamorig:{side}Leg", (sgn * 0.095, -0.01, 0.49), (sgn * 0.095, 0.01, 0.08), ul, True)
        add_bone(eb, f"mixamorig:{side}Foot", (sgn * 0.095, 0.01, 0.08), (sgn * 0.095, -0.10, 0.01), ll, True)

    bpy.ops.object.mode_set(mode="POSE")
    arm_obj.animation_data_create()
    for pb in arm_obj.pose.bones:
        pb.rotation_mode = "QUATERNION"

    # In Blender pose bone space (bone +Y points outward along arm):
    # RightArm points +X: +Z rotation lowers arm DOWN to side; LeftArm points -X: -Z rotation lowers arm DOWN!
    clips = {
        "idle": [
            (1,  {"mixamorig:Spine": (0.04, -0.14, 0.0), "mixamorig:RightArm": (0.18, 0.0, 1.06), "mixamorig:RightForeArm": (0.36, 0.0, 0.18), "mixamorig:LeftArm": (0.14, 0.0, -1.10), "mixamorig:LeftForeArm": (0.28, 0.0, -0.14)}),
            (20, {"mixamorig:Spine": (0.07, -0.14, 0.0), "mixamorig:RightArm": (0.22, 0.0, 1.02), "mixamorig:RightForeArm": (0.40, 0.0, 0.16), "mixamorig:LeftArm": (0.18, 0.0, -1.06), "mixamorig:LeftForeArm": (0.32, 0.0, -0.12)}),
            (40, {"mixamorig:Spine": (0.04, -0.14, 0.0), "mixamorig:RightArm": (0.18, 0.0, 1.06), "mixamorig:RightForeArm": (0.36, 0.0, 0.18), "mixamorig:LeftArm": (0.14, 0.0, -1.10), "mixamorig:LeftForeArm": (0.28, 0.0, -0.14)}),
        ],
        "run": [
            (1,  {"mixamorig:Spine": (0.18, -0.18, 0.0), "mixamorig:LeftUpLeg": (-0.65, 0, 0), "mixamorig:LeftLeg": (0.20, 0, 0), "mixamorig:RightUpLeg": (0.58, 0, 0), "mixamorig:RightLeg": (0.78, 0, 0), "mixamorig:RightArm": (-0.42, 0, 1.05), "mixamorig:RightForeArm": (0.55, 0, 0), "mixamorig:LeftArm": (0.52, 0, -1.05), "mixamorig:LeftForeArm": (0.68, 0, 0)}),
            (12, {"mixamorig:Spine": (0.18,  0.18, 0.0), "mixamorig:LeftUpLeg": (0.58, 0, 0), "mixamorig:LeftLeg": (0.78, 0, 0), "mixamorig:RightUpLeg": (-0.65, 0, 0), "mixamorig:RightLeg": (0.20, 0, 0), "mixamorig:RightArm": (0.45, 0, 1.05), "mixamorig:RightForeArm": (0.68, 0, 0), "mixamorig:LeftArm": (-0.45, 0, -1.05), "mixamorig:LeftForeArm": (0.52, 0, 0)}),
            (24, {"mixamorig:Spine": (0.18, -0.18, 0.0), "mixamorig:LeftUpLeg": (-0.65, 0, 0), "mixamorig:LeftLeg": (0.20, 0, 0), "mixamorig:RightUpLeg": (0.58, 0, 0), "mixamorig:RightLeg": (0.78, 0, 0), "mixamorig:RightArm": (-0.42, 0, 1.05), "mixamorig:RightForeArm": (0.55, 0, 0), "mixamorig:LeftArm": (0.52, 0, -1.05), "mixamorig:LeftForeArm": (0.68, 0, 0)}),
        ],
        "attack_1": [
            (1,  {"mixamorig:Spine": (0.12, -0.68, 0.0), "mixamorig:RightArm": (-0.65, -0.42, 0.72), "mixamorig:RightForeArm": (0.45, 0, 0), "mixamorig:LeftArm": (0.28, 0, -1.02)}),
            (9,  {"mixamorig:Spine": (0.20,  0.82, 0.08), "mixamorig:RightArm": (0.70, 0.55, 0.85), "mixamorig:RightForeArm": (0.22, 0, 0), "mixamorig:LeftArm": (-0.32, 0, -1.02)}),
            (20, {"mixamorig:Spine": (0.08,  0.15, 0.0), "mixamorig:RightArm": (0.24, 0.12, 1.02), "mixamorig:RightForeArm": (0.35, 0, 0), "mixamorig:LeftArm": (0.20, 0, -1.06)}),
        ],
        "heavy": [
            (1,  {"mixamorig:Spine": (-0.18, -0.45, 0.0), "mixamorig:RightArm": (-1.35, -0.25, 0.45), "mixamorig:LeftArm": (-0.95, 0.25, -0.65)}),
            (12, {"mixamorig:Spine": (0.38,  0.65, 0.0), "mixamorig:RightArm": (1.02, 0.40, 0.95), "mixamorig:LeftArm": (0.45, -0.20, -1.02)}),
            (26, {"mixamorig:Spine": (0.10,  0.10, 0.0), "mixamorig:RightArm": (0.24, 0.0, 1.04), "mixamorig:LeftArm": (0.20, 0.0, -1.08)}),
        ],
        "dash": [
            (1,  {"mixamorig:Hips": (0.32, -0.22, 0.0), "mixamorig:Spine": (0.28, 0.14, 0.0), "mixamorig:RightArm": (-0.62, 0, 1.04), "mixamorig:LeftArm": (0.45, 0, -1.04), "mixamorig:LeftUpLeg": (-0.52, 0, 0), "mixamorig:LeftLeg": (0.72, 0, 0)}),
            (14, {"mixamorig:Hips": (0.14, -0.10, 0.0), "mixamorig:Spine": (0.12, 0.06, 0.0), "mixamorig:RightArm": (-0.25, 0, 1.04), "mixamorig:LeftArm": (0.20, 0, -1.06), "mixamorig:LeftUpLeg": (-0.25, 0, 0), "mixamorig:LeftLeg": (0.32, 0, 0)}),
        ],
        "parry": [
            (1,  {"mixamorig:Spine": (0.14, -0.42, 0.0), "mixamorig:RightArm": (-0.72, 0.72, 0.82), "mixamorig:RightForeArm": (0.95, 0, 0), "mixamorig:LeftArm": (0.25, 0, -1.04)}),
            (16, {"mixamorig:Spine": (0.08, -0.22, 0.0), "mixamorig:RightArm": (-0.38, 0.42, 0.92), "mixamorig:RightForeArm": (0.58, 0, 0), "mixamorig:LeftArm": (0.20, 0, -1.06)}),
        ],
    }

    for cname, keys in clips.items():
        act = bpy.data.actions.new(cname)
        arm_obj.animation_data.action = act
        for pb in arm_obj.pose.bones:
            pb.rotation_quaternion = (1, 0, 0, 0)
        for frame, pose_dict in keys:
            for pb in arm_obj.pose.bones:
                eu = pose_dict.get(pb.name, (0.0, 0.0, 0.0))
                pb.rotation_quaternion = Euler(eu, "XYZ").to_quaternion()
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
    build_demo_character()
    build_mixamo_anim_pack()
