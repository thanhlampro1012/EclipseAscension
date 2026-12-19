"""
Wave-7B-1 — 3 Brand-New Bespoke PBR-Textured Bosses (Blender 4.3.2)
Eliminates Hero VRM reuse (fox, duelist) and Drake fallback (storm):
  1. fox.glb     : ẢNH VŨ LINH HỒ — Kitsune Spirit Sovereign (sculpted Kitsune mask,
                   tall fox ears, crimson-ivory silk brocade kimono PBR, 9 sculpted
                   spirit tails with flame tips + UAL1 20 bones + 9 tail/sleeve spring bones)
  2. duelist.glb : BẠCH KIẾM CƠ — Astral Silver Blade-Mistress (wide silver-edged
                   fencing brim hat, luminous blindfold visor, asymmetric gothic coat PBR,
                   twin swallowtail coat streamers + UAL1 20 bones + 9 cloak spring bones)
  3. storm.glb   : CỬU THIÊN LÔI LONG — Raijin Thunder-Sovereign Dragon (15-bone custom
                   dragon rig for drake.gd, cobalt-indigo overlapping PBR dragon scales,
                   6 Raijin thunder-drum halo rings, swept lightning horns, plasma storm wings,
                   forked twin-blade thunder tail)

100% original procedural 3D art (CC0 / Project Original).
"""
import bpy
import bmesh
import math
import os
import hashlib
from mathutils import Euler, Matrix, Vector

ROOT = r"d:\GITHUB\EclipseAscension\custom_assets"
UAL_GLB = os.path.join(ROOT, "animations", "quaternius_ual1_cc0.glb")
BOSSES_DIR = os.path.join(ROOT, "bosses")
TEX_DIR = r"d:\GITHUB\EclipseAscension\_temp\pbr_tex"


def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    os.makedirs(BOSSES_DIR, exist_ok=True)


def apply_box_uv(bm, uv_scale=1.6):
    uv_layer = bm.loops.layers.uv.verify()
    for f in bm.faces:
        n = f.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for loop in f.loops:
            co = loop.vert.co
            if az >= ax and az >= ay:
                u, v = co.x * uv_scale, co.y * uv_scale
            elif ax >= ay:
                u, v = co.y * uv_scale, co.z * uv_scale
            else:
                u, v = co.x * uv_scale, co.z * uv_scale
            loop[uv_layer].uv = (u, v)


def make_pbr_mat(name, tex_prefix=None, base_rgba=(0.5, 0.5, 0.5, 1.0), metallic=0.35, roughness=0.38,
                 emit_rgba=None, emit_strength=0.0, normal_strength=0.95):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = base_rgba
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness

    if tex_prefix:
        alb_p = os.path.join(TEX_DIR, f"{tex_prefix}_albedo.png")
        nrm_p = os.path.join(TEX_DIR, f"{tex_prefix}_normal.png")
        rgh_p = os.path.join(TEX_DIR, f"{tex_prefix}_rough.png")
        em_p = os.path.join(TEX_DIR, f"{tex_prefix}_emit.png")
        if os.path.exists(alb_p):
            img_a = bpy.data.images.load(alb_p, check_existing=True)
            img_a.pack()
            ta = nt.nodes.new("ShaderNodeTexImage")
            ta.image = img_a
            nt.links.new(ta.outputs["Color"], bsdf.inputs["Base Color"])
        if os.path.exists(rgh_p):
            img_r = bpy.data.images.load(rgh_p, check_existing=True)
            img_r.colorspace_settings.name = "Non-Color"
            img_r.pack()
            tr = nt.nodes.new("ShaderNodeTexImage")
            tr.image = img_r
            nt.links.new(tr.outputs["Color"], bsdf.inputs["Roughness"])
        if os.path.exists(nrm_p):
            img_n = bpy.data.images.load(nrm_p, check_existing=True)
            img_n.colorspace_settings.name = "Non-Color"
            img_n.pack()
            tn = nt.nodes.new("ShaderNodeTexImage")
            tn.image = img_n
            nm = nt.nodes.new("ShaderNodeNormalMap")
            nm.inputs["Strength"].default_value = normal_strength
            nt.links.new(tn.outputs["Color"], nm.inputs["Color"])
            nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
        if os.path.exists(em_p) and emit_strength > 0.0:
            img_e = bpy.data.images.load(em_p, check_existing=True)
            img_e.pack()
            te = nt.nodes.new("ShaderNodeTexImage")
            te.image = img_e
            if "Emission Color" in bsdf.inputs:
                nt.links.new(te.outputs["Color"], bsdf.inputs["Emission Color"])
                bsdf.inputs["Emission Strength"].default_value = emit_strength
            elif "Emission" in bsdf.inputs:
                nt.links.new(te.outputs["Color"], bsdf.inputs["Emission"])
    elif emit_rgba is not None and emit_strength > 0.0:
        if "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = emit_rgba
            bsdf.inputs["Emission Strength"].default_value = emit_strength
        elif "Emission" in bsdf.inputs:
            bsdf.inputs["Emission"].default_value = emit_rgba
    return mat


def add_mesh_obj(name, bm, mat, smooth=True, parent=None, uv_scale=1.6):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    apply_box_uv(bm, uv_scale)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    if smooth:
        for p in mesh.polygons:
            p.use_smooth = True
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(mat)
    if parent is not None:
        obj.parent = parent
    return obj


def loft_profile(bm, rings, cap_start=True, cap_end=True, mat_idx=0):
    vr = [[bm.verts.new(Vector(p)) for p in ring] for ring in rings]
    n = len(vr[0])
    for r in range(len(vr) - 1):
        a, b = vr[r], vr[r + 1]
        for i in range(n):
            ni = (i + 1) % n
            try:
                f = bm.faces.new((a[i], a[ni], b[ni], b[i]))
                f.material_index = mat_idx
            except ValueError:
                pass
    if cap_start and n >= 3:
        try:
            f = bm.faces.new(list(reversed(vr[0])))
            f.material_index = mat_idx
        except ValueError:
            pass
    if cap_end and n >= 3:
        try:
            f = bm.faces.new(vr[-1])
            f.material_index = mat_idx
        except ValueError:
            pass


def loft_tube(bm, points, radii_xy, segs=12, mat_idx=0, cap_start=True, cap_end=True):
    rings = []
    n_pts = len(points)
    for idx in range(n_pts):
        p = Vector(points[idx])
        if idx == 0:
            tan = (Vector(points[1]) - p).normalized()
        elif idx == n_pts - 1:
            tan = (p - Vector(points[idx - 1])).normalized()
        else:
            tan = (Vector(points[idx + 1]) - Vector(points[idx - 1])).normalized()
        if tan.length < 1e-5:
            tan = Vector((0, 1, 0))
        up = Vector((0, 0, 1)) if abs(tan.z) < 0.90 else Vector((1, 0, 0))
        right = tan.cross(up).normalized()
        up_o = right.cross(tan).normalized()
        rx, rz = radii_xy[idx]
        ring = []
        for s in range(segs):
            a = s * math.tau / segs
            ring.append(p + right * (math.cos(a) * rx) + up_o * (math.sin(a) * rz))
        rings.append(ring)
    loft_profile(bm, rings, cap_start, cap_end, mat_idx)


def add_cyl(bm, p0, p1, r0, r1, segs=12, cap=True, mat_idx=0):
    loft_tube(bm, [p0, p1], [(r0, r0), (r1, r1)], segs, mat_idx, cap, cap)


def add_box(bm, center, size, rot_euler=(0, 0, 0), mat_idx=0):
    m = Matrix.Translation(Vector(center)) @ Euler(rot_euler).to_matrix().to_4x4() @ Matrix.Diagonal((size[0], size[1], size[2], 1.0))
    ret = bmesh.ops.create_cube(bm, size=1.0, matrix=m)
    vset = set(ret["verts"])
    for f in bm.faces:
        if all(v in vset for v in f.verts):
            f.material_index = mat_idx


def add_spike(bm, p0, p1, rb, segs=6, mat_idx=0):
    v0, v1 = Vector(p0), Vector(p1)
    axis = v1 - v0
    if axis.length < 1e-5:
        return
    z_d = axis.normalized()
    up = Vector((0, 0, 1)) if abs(z_d.z) < 0.92 else Vector((1, 0, 0))
    x_d = up.cross(z_d).normalized()
    y_d = z_d.cross(x_d).normalized()
    bv = [bm.verts.new(v0 + (x_d * math.cos(i * math.tau / segs) + y_d * math.sin(i * math.tau / segs)) * rb) for i in range(segs)]
    tv = bm.verts.new(v1)
    for i in range(segs):
        try:
            f = bm.faces.new((bv[i], bv[(i + 1) % segs], tv))
            f.material_index = mat_idx
        except ValueError:
            pass
    try:
        f = bm.faces.new(list(reversed(bv)))
        f.material_index = mat_idx
    except ValueError:
        pass


def add_sphere(bm, center, rad_xyz, segs=14, rings=10, mat_idx=0):
    m = Matrix.Translation(Vector(center)) @ Matrix.Diagonal((rad_xyz[0], rad_xyz[1], rad_xyz[2], 1.0))
    ret = bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=1.0, matrix=m)
    vset = set(ret["verts"])
    for f in bm.faces:
        if all(v in vset for v in f.verts):
            f.material_index = mat_idx


def add_ring(bm, center, rad, tube_r, rot=(0, 0, 0), segs=24, t_segs=6, mat_idx=0):
    c = Vector(center)
    rm = Euler(rot).to_matrix()
    rings = []
    for i in range(segs):
        a = i * math.tau / segs
        ca, sa = math.cos(a), math.sin(a)
        pt = Vector((ca * rad, 0.0, sa * rad))
        rad_v = Vector((ca, 0.0, sa))
        ring = []
        for j in range(t_segs):
            b = j * math.tau / t_segs
            off = rad_v * (math.cos(b) * tube_r) + Vector((0.0, math.sin(b) * tube_r, 0.0))
            ring.append(bm.verts.new(c + rm @ (pt + off)))
        rings.append(ring)
    for i in range(segs):
        ra, rb = rings[i], rings[(i + 1) % segs]
        for j in range(t_segs):
            nj = (j + 1) % t_segs
            try:
                f = bm.faces.new((ra[j], ra[nj], rb[nj], rb[j]))
                f.material_index = mat_idx
            except ValueError:
                pass


def export_glb(filepath):
    bpy.ops.export_scene.gltf(
        filepath=filepath,
        export_format="GLB",
        export_yup=True,
        export_apply=False,
        export_materials="EXPORT",
        export_skins=True,
        export_animations=False,
        export_image_format="AUTO",
    )
    h = hashlib.sha256(open(filepath, "rb").read()).hexdigest()
    print(f"EXPORTED {os.path.basename(filepath)} ({os.path.getsize(filepath)} B) SHA256={h}")


def setup_ual1_with_springs():
    reset_scene()
    bpy.ops.import_scene.gltf(filepath=UAL_GLB)
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    for act in list(bpy.data.actions):
        bpy.data.actions.remove(act, do_unlink=True)
    if arm.animation_data:
        for tr in list(arm.animation_data.nla_tracks):
            arm.animation_data.nla_tracks.remove(tr)
        arm.animation_data.action = None
    for obj in list(bpy.data.objects):
        if obj.type == "MESH":
            bpy.data.objects.remove(obj, do_unlink=True)

    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm.data.edit_bones
    upper_ch = eb.get("DEF-spine.003") or eb.get("DEF-spine.002") or eb.get("DEF-hips")
    chest_tail = upper_ch.tail.copy()
    cape_specs = [("cape_l", -0.22, 0.15), ("cape_c", 0.0, 0.18), ("cape_r", 0.22, 0.15)]
    for cname, cx, cy in cape_specs:
        parent_b = upper_ch
        prev_pt = Vector((cx, chest_tail.y + cy, chest_tail.z - 0.05))
        for seg in range(3):
            b = eb.new(f"{cname}_{seg}")
            b.parent = parent_b
            b.head = prev_pt
            nxt = prev_pt + Vector((cx * 0.24, 0.07, -0.38))
            b.tail = nxt
            parent_b = b
            prev_pt = nxt
    bpy.ops.object.mode_set(mode="OBJECT")
    return arm, chest_tail, cape_specs


def build_rig_part(arm, name, bm, mat, weights, smooth=True, uv_scale=1.8):
    obj = add_mesh_obj(name, bm, mat, smooth=smooth, uv_scale=uv_scale)
    obj.parent = arm
    mod = obj.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = arm
    vids = [v.index for v in obj.data.vertices]
    for bn, w in weights:
        vg = obj.vertex_groups.new(name=bn)
        vg.add(vids, w, "REPLACE")
    return obj


# ==============================================================================
# 1. FOX — ẢNH VŨ LINH HỒ (Kitsune Spirit Sovereign — Zero Hero VRM Reuse!)
# ==============================================================================
def build_fox_boss():
    arm, chest_tail, cape_specs = setup_ual1_with_springs()

    def bh(n):
        b = arm.data.bones.get(n)
        return b.head_local.copy() if b else Vector((0, 0, 1))

    def bt(n):
        b = arm.data.bones.get(n)
        return b.tail_local.copy() if b else Vector((0, 0, 1.2))

    def bm_mid(n, t=0.5):
        return bh(n).lerp(bt(n), t)

    m_silk = make_pbr_mat("fox_brocade_silk", "boss_fox", (1, 1, 1, 1), metallic=0.14, roughness=0.46, emit_strength=0.95)
    m_ivory = make_pbr_mat("fox_lacquer_mask", None, (0.96, 0.92, 0.94, 1.0), metallic=0.22, roughness=0.24)
    m_gold = make_pbr_mat("fox_spirit_gold", "boss_gold", (1, 1, 1, 1), metallic=0.88, roughness=0.20)
    m_dark = make_pbr_mat("fox_obsidian_boots", None, (0.12, 0.05, 0.10, 1.0), metallic=0.42, roughness=0.35)
    m_glow = make_pbr_mat("boss_glow_fox", None, (1.0, 0.30, 0.64, 1.0), metallic=0.05, roughness=0.12,
                          emit_rgba=(1.0, 0.28, 0.62, 1.0), emit_strength=6.0)

    hips_p = bh("DEF-hips")
    sp1, sp2, sp3 = bm_mid("DEF-spine.001"), bm_mid("DEF-spine.002"), bm_mid("DEF-spine.003")
    neck_p = bh("DEF-neck")
    head_p = bm_mid("DEF-head", 0.48)

    # Slender Kitsune Torso & Kimono Obi Sash
    bm = bmesh.new()
    rings = []
    for z_p, rx, ry in [
        (hips_p.z - 0.08, 0.16, 0.13),
        (sp1.z, 0.12, 0.10),
        (sp2.z, 0.16, 0.125),
        (sp3.z, 0.18, 0.13),
        (neck_p.z - 0.01, 0.085, 0.085),
    ]:
        rings.append([(rx * math.cos(k * math.tau / 14), ry * math.sin(k * math.tau / 14) + sp2.y, z_p) for k in range(14)])
    loft_profile(bm, rings)
    # Flared split kimono skirt panels
    for s in (-1, 1):
        for k in range(3):
            ang = s * (0.28 + k * 0.26)
            add_box(bm, hips_p + Vector((math.sin(ang) * 0.20, -math.cos(ang) * 0.14 + 0.06, -0.26)),
                    (0.16, 0.032, 0.56), (0.16, s * 0.14, ang))
    build_rig_part(arm, "FoxKimonoTorso", bm, m_silk, [("DEF-spine.002", 0.65), ("DEF-hips", 0.35)], True, 2.2)

    # Ornate Gold Obi Knot + Floating Spirit-Flame Halo behind shoulders
    bm_g = bmesh.new()
    add_cyl(bm_g, Vector((0, sp1.y, sp1.z - 0.05)), Vector((0, sp1.y, sp1.z + 0.09)), 0.155, 0.155, 16)
    add_box(bm_g, Vector((0, sp1.y + 0.17, sp1.z + 0.02)), (0.26, 0.11, 0.18), (0.12, 0, 0))
    # Floating Fox-Fire Crescent Ring behind upper back
    add_ring(bm_g, sp3 + Vector((0, 0.26, 0.20)), 0.42, 0.018, (0, 0, 0), 28, 6)
    for fi in range(5):
        a = -1.1 + fi * 0.55
        p_orb = sp3 + Vector((math.sin(a) * 0.52, 0.26, 0.20 + math.cos(a) * 0.52))
        add_spike(bm_g, p_orb, p_orb + Vector((0, 0, 0.18)), 0.036, 6)
    build_rig_part(arm, "FoxGoldRegalia", bm_g, m_gold, [("DEF-spine.003", 1.0)], True, 2.0)

    # Sculpted Kitsune Mask Head + Tall Upright Fox Ears + Twin Hair-Streamers
    bm_h = bmesh.new()
    add_sphere(bm_h, head_p + Vector((0, 0.0, 0.02)), (0.115, 0.125, 0.135), 16, 12)
    # Pointed Kitsune Snout Mask protruding forward (-Y in Blender)
    loft_tube(bm_h, [head_p + Vector((0, -0.07, 0.02)), head_p + Vector((0, -0.155, 0.00)), head_p + Vector((0, -0.20, -0.02))],
              [(0.095, 0.10), (0.058, 0.068), (0.018, 0.022)], 10)
    # Tall swept-back Kitsune Ears (unmistakable silhouette!)
    for s in (-1, 1):
        loft_tube(bm_h, [
            head_p + Vector((s * 0.075, 0.0, 0.11)),
            head_p + Vector((s * 0.135, 0.03, 0.27)),
            head_p + Vector((s * 0.175, 0.07, 0.41)),
        ], [(0.052, 0.032), (0.038, 0.022), (0.008, 0.006)], 8)
    build_rig_part(arm, "FoxMaskHead", bm_h, m_ivory, [("DEF-head", 1.0)], True, 2.5)

    # Glowing Kitsune Slit Eyes + Floating Fox-Fire Orbs + Ear Inner Glow
    bm_gl = bmesh.new()
    for s in (-1, 1):
        add_box(bm_gl, head_p + Vector((s * 0.048, -0.138, 0.04)), (0.044, 0.018, 0.018), (0, 0, s * 0.34))
        add_spike(bm_gl, head_p + Vector((s * 0.09, -0.01, 0.14)), head_p + Vector((s * 0.155, 0.05, 0.35)), 0.022, 5)
    for fi in range(5):
        a = -1.1 + fi * 0.55
        p_orb = sp3 + Vector((math.sin(a) * 0.52, 0.26, 0.20 + math.cos(a) * 0.52))
        add_sphere(bm_gl, p_orb + Vector((0, 0, 0.05)), (0.055, 0.055, 0.075), 10, 8)
    build_rig_part(arm, "FoxSpiritGlow", bm_gl, m_glow, [("DEF-head", 0.5), ("DEF-spine.003", 0.5)], True, 2.0)

    # Limbs (Flowing Wide Kimono Sleeves + Clawed Lacquer Gauntlets + Armored Tabi Greaves)
    for side, s in (("L", -1.0), ("R", 1.0)):
        bm_ua = bmesh.new()
        add_cyl(bm_ua, bh(f"DEF-upper_arm.{side}"), bt(f"DEF-upper_arm.{side}"), 0.058, 0.052, 10)
        # Wide sweeping kimono shoulder sleeve
        add_box(bm_ua, bm_mid(f"DEF-upper_arm.{side}") + Vector((s * 0.05, 0.03, -0.12)), (0.14, 0.18, 0.30), (0.12, s * 0.22, 0))
        build_rig_part(arm, f"FoxUpperArm_{side}", bm_ua, m_silk, [(f"DEF-upper_arm.{side}", 1.0)], True, 2.2)

        bm_fa = bmesh.new()
        add_cyl(bm_fa, bh(f"DEF-forearm.{side}"), bt(f"DEF-forearm.{side}"), 0.048, 0.040, 10)
        add_box(bm_fa, bm_mid(f"DEF-forearm.{side}") + Vector((s * 0.03, 0.05, -0.14)), (0.11, 0.20, 0.28), (0.18, s * 0.15, 0))
        build_rig_part(arm, f"FoxForearm_{side}", bm_fa, m_dark, [(f"DEF-forearm.{side}", 1.0)], True, 2.2)

        bm_th = bmesh.new()
        add_cyl(bm_th, bh(f"DEF-thigh.{side}"), bt(f"DEF-thigh.{side}"), 0.088, 0.068, 12)
        build_rig_part(arm, f"FoxThigh_{side}", bm_th, m_silk, [(f"DEF-thigh.{side}", 1.0)], True, 2.2)

        bm_sh = bmesh.new()
        add_cyl(bm_sh, bh(f"DEF-shin.{side}"), bt(f"DEF-shin.{side}"), 0.062, 0.044, 12)
        add_box(bm_sh, bt(f"DEF-shin.{side}") + Vector((0, -0.06, -0.03)), (0.085, 0.20, 0.075))
        build_rig_part(arm, f"FoxShin_{side}", bm_sh, m_dark, [(f"DEF-shin.{side}", 1.0)], True, 2.2)

    # 9 Sweeping Sculpted Spirit Tails fanning grandly behind the Kitsune (weighted to spring bones!)
    bm_tails = bmesh.new()
    bm_tips = bmesh.new()
    tail_base = hips_p + Vector((0, 0.14, 0.04))
    for ti in range(9):
        u = (ti / 8.0) * 2.0 - 1.0
        ang_yaw = u * 1.18
        elev = 0.24 + (1.0 - abs(u)) * 0.68
        p0 = tail_base + Vector((u * 0.12, 0.0, 0.0))
        p1 = p0 + Vector((math.sin(ang_yaw) * 0.45, math.cos(ang_yaw) * 0.42, 0.22 * elev))
        p2 = p1 + Vector((math.sin(ang_yaw) * 0.56, math.cos(ang_yaw) * 0.50, 0.52 * elev))
        p3 = p2 + Vector((math.sin(ang_yaw) * 0.36, math.cos(ang_yaw) * 0.32, 0.54 * elev))
        loft_tube(bm_tails, [p0, p1, p2, p3], [(0.055, 0.055), (0.125, 0.115), (0.105, 0.095), (0.025, 0.025)], 10)
        add_spike(bm_tips, p2.lerp(p3, 0.45), p3 + Vector((math.sin(ang_yaw) * 0.18, math.cos(ang_yaw) * 0.16, 0.24)), 0.068, 6)
    t_obj = add_mesh_obj("FoxNineTails", bm_tails, m_ivory, True, uv_scale=1.8)
    t_obj.parent = arm
    t_obj.modifiers.new("Armature", "ARMATURE").object = arm
    for cname, _, _ in cape_specs:
        for seg in range(3):
            t_obj.vertex_groups.new(name=f"{cname}_{seg}")
    t_obj.vertex_groups.new(name="DEF-hips")
    for v in t_obj.data.vertices:
        dist = (v.co - tail_base).length
        if dist < 0.20:
            t_obj.vertex_groups["DEF-hips"].add([v.index], 1.0, "REPLACE")
        else:
            ch = "cape_l" if v.co.x < -0.18 else ("cape_r" if v.co.x > 0.18 else "cape_c")
            seg = 0 if dist < 0.65 else (1 if dist < 1.15 else 2)
            t_obj.vertex_groups[f"{ch}_{seg}"].add([v.index], 1.0, "REPLACE")
    build_rig_part(arm, "FoxTailFlameTips", bm_tips, m_glow, [("cape_c_2", 0.5), ("DEF-hips", 0.5)], True, 2.0)

    bpy.ops.object.select_all(action="SELECT")
    export_glb(os.path.join(BOSSES_DIR, "fox.glb"))


# ==============================================================================
# 2. DUELIST — BẠCH KIẾM CƠ (Astral Silver Blade-Mistress — Zero Hero VRM Reuse!)
# ==============================================================================
def build_duelist_boss():
    arm, chest_tail, cape_specs = setup_ual1_with_springs()

    def bh(n):
        b = arm.data.bones.get(n)
        return b.head_local.copy() if b else Vector((0, 0, 1))

    def bt(n):
        b = arm.data.bones.get(n)
        return b.tail_local.copy() if b else Vector((0, 0, 1.2))

    def bm_mid(n, t=0.5):
        return bh(n).lerp(bt(n), t)

    m_coat = make_pbr_mat("duelist_gothic_coat", "boss_duelist", (1, 1, 1, 1), metallic=0.22, roughness=0.40, emit_strength=0.9)
    m_silver = make_pbr_mat("duelist_silver_plate", "boss_archon", (0.86, 0.90, 1.0, 1.0), metallic=0.88, roughness=0.18)
    m_dark = make_pbr_mat("duelist_obsidian_hat", None, (0.07, 0.08, 0.14, 1.0), metallic=0.38, roughness=0.32)
    m_glow = make_pbr_mat("boss_glow_duelist", None, (0.78, 0.30, 1.0, 1.0), metallic=0.05, roughness=0.10,
                          emit_rgba=(0.76, 0.28, 1.0, 1.0), emit_strength=6.2)

    hips_p = bh("DEF-hips")
    sp1, sp2, sp3 = bm_mid("DEF-spine.001"), bm_mid("DEF-spine.002"), bm_mid("DEF-spine.003")
    neck_p = bh("DEF-neck")
    head_p = bm_mid("DEF-head", 0.48)

    # Tailored High-Collar Fencing Doublet + Asymmetric Mantle Shoulder
    bm = bmesh.new()
    rings = []
    for z_p, rx, ry in [
        (hips_p.z - 0.06, 0.155, 0.125),
        (sp1.z, 0.125, 0.105),
        (sp2.z, 0.17, 0.13),
        (sp3.z, 0.195, 0.14),
        (neck_p.z + 0.05, 0.12, 0.115),  # High aristocratic popped collar!
    ]:
        rings.append([(rx * math.cos(k * math.tau / 14), ry * math.sin(k * math.tau / 14) + sp2.y, z_p) for k in range(14)])
    loft_profile(bm, rings)
    build_rig_part(arm, "DuelistCoat", bm, m_coat, [("DEF-spine.002", 0.7), ("DEF-hips", 0.3)], True, 2.2)

    # Asymmetric Silver Pauldron + Crossed Rapier Sash + Back Crescent Moon Halo
    bm_s = bmesh.new()
    add_sphere(bm_s, bh("DEF-upper_arm.L") + Vector((-0.06, 0.0, 0.06)), (0.14, 0.13, 0.11), 12, 8)
    add_spike(bm_s, bh("DEF-upper_arm.L") + Vector((-0.14, 0.02, 0.10)), bh("DEF-upper_arm.L") + Vector((-0.34, 0.06, 0.28)), 0.045, 5)
    add_box(bm_s, sp2 + Vector((0, -0.14, 0.0)), (0.30, 0.03, 0.045), (0, 0.55, 0))
    # Wide-brimmed Cavalier/Ronin Fencing Hat rim!
    add_cyl(bm_s, head_p + Vector((0, 0, 0.115)), head_p + Vector((0, 0, 0.14)), 0.38, 0.36, 24)
    # Asymmetric Silver Crescent Finial on Hat + Floating Half-Moon behind right shoulder
    add_ring(bm_s, sp3 + Vector((0.26, 0.22, 0.22)), 0.34, 0.022, (0.2, 0.3, 0.0), 22, 6)
    build_rig_part(arm, "DuelistSilverTrim", bm_s, m_silver, [("DEF-spine.003", 0.65), ("DEF-head", 0.35)], True, 2.0)

    # Sculpted Head + Wide-Brimmed Dark Hat Crown + Silver-Violet Blindfold Visor
    bm_h = bmesh.new()
    add_sphere(bm_h, head_p, (0.108, 0.116, 0.128), 14, 10)
    # Tall sleek pointed hat crown tilted dramatically
    loft_tube(bm_h, [
        head_p + Vector((0, 0.0, 0.10)),
        head_p + Vector((0.02, 0.03, 0.26)),
        head_p + Vector((0.06, 0.09, 0.38)),
    ], [(0.14, 0.15), (0.09, 0.10), (0.02, 0.02)], 14)
    # Sweeping feather plume off left brim
    loft_tube(bm_h, [
        head_p + Vector((-0.16, 0.0, 0.16)),
        head_p + Vector((-0.34, 0.14, 0.28)),
        head_p + Vector((-0.44, 0.30, 0.22)),
    ], [(0.024, 0.015), (0.055, 0.016), (0.012, 0.008)], 8)
    build_rig_part(arm, "DuelistHeadHat", bm_h, m_dark, [("DEF-head", 1.0)], True, 2.2)

    bm_gl = bmesh.new()
    add_box(bm_gl, head_p + Vector((0, -0.112, 0.015)), (0.16, 0.028, 0.034))
    add_ring(bm_gl, head_p + Vector((0, 0, 0.135)), 0.37, 0.012, (0, 0, 0), 24, 5)
    build_rig_part(arm, "DuelistGlowVisor", bm_gl, m_glow, [("DEF-head", 1.0)], True, 2.0)

    for side, s in (("L", -1.0), ("R", 1.0)):
        bm_ua = bmesh.new()
        add_cyl(bm_ua, bh(f"DEF-upper_arm.{side}"), bt(f"DEF-upper_arm.{side}"), 0.054, 0.048, 10)
        build_rig_part(arm, f"DuelistUA_{side}", bm_ua, m_coat, [(f"DEF-upper_arm.{side}", 1.0)], True, 2.2)
        bm_fa = bmesh.new()
        add_cyl(bm_fa, bh(f"DEF-forearm.{side}"), bt(f"DEF-forearm.{side}"), 0.046, 0.038, 10)
        add_cyl(bm_fa, bm_mid(f"DEF-forearm.{side}", 0.4), bt(f"DEF-forearm.{side}"), 0.056, 0.048, 10)
        build_rig_part(arm, f"DuelistFA_{side}", bm_fa, m_silver, [(f"DEF-forearm.{side}", 1.0)], True, 2.2)
        bm_th = bmesh.new()
        add_cyl(bm_th, bh(f"DEF-thigh.{side}"), bt(f"DEF-thigh.{side}"), 0.084, 0.064, 12)
        build_rig_part(arm, f"DuelistTh_{side}", bm_th, m_dark, [(f"DEF-thigh.{side}", 1.0)], True, 2.2)
        bm_sh = bmesh.new()
        add_cyl(bm_sh, bh(f"DEF-shin.{side}"), bt(f"DEF-shin.{side}"), 0.062, 0.044, 12)
        add_box(bm_sh, bt(f"DEF-shin.{side}") + Vector((0, -0.06, -0.03)), (0.08, 0.21, 0.075))
        build_rig_part(arm, f"DuelistSh_{side}", bm_sh, m_silver, [(f"DEF-shin.{side}", 1.0)], True, 2.2)

    # Twin Dramatic Swallowtail Coat-Tails weighted to spring cape bones!
    bm_cape = bmesh.new()
    top_z = hips_p.z + 0.14
    for s in (-1.0, 1.0):
        rows, cols = 6, 4
        grid = []
        for r in range(rows):
            u = r / float(rows - 1)
            row_v = []
            for c in range(cols):
                v = c / float(cols - 1)
                x = s * (0.06 + v * (0.18 + u * 0.18) + u * 0.10)
                y = hips_p.y + 0.14 + u * 0.34
                z = top_z - u * (0.98 + 0.18 * v)
                row_v.append(bm_cape.verts.new((x, y, z)))
            grid.append(row_v)
        for r in range(rows - 1):
            for c in range(cols - 1):
                bm_cape.faces.new((grid[r][c], grid[r][c + 1], grid[r + 1][c + 1], grid[r + 1][c]))
    bmesh.ops.solidify(bm_cape, geom=bm_cape.faces[:] + bm_cape.edges[:] + bm_cape.verts[:], thickness=0.014)
    c_obj = add_mesh_obj("DuelistSwallowtails", bm_cape, m_coat, True, uv_scale=2.0)
    c_obj.parent = arm
    c_obj.modifiers.new("Armature", "ARMATURE").object = arm
    for cname, _, _ in cape_specs:
        for seg in range(3):
            c_obj.vertex_groups.new(name=f"{cname}_{seg}")
    c_obj.vertex_groups.new(name="DEF-hips")
    for v in c_obj.data.vertices:
        u = max(0.0, min(1.0, (top_z - v.co.z) / 1.15))
        if u < 0.12:
            c_obj.vertex_groups["DEF-hips"].add([v.index], 1.0, "REPLACE")
        else:
            ch = "cape_l" if v.co.x < 0.0 else "cape_r"
            seg = 0 if u < 0.42 else (1 if u < 0.74 else 2)
            c_obj.vertex_groups[f"{ch}_{seg}"].add([v.index], 1.0, "REPLACE")

    bpy.ops.object.select_all(action="SELECT")
    export_glb(os.path.join(BOSSES_DIR, "duelist.glb"))


# ==============================================================================
# 3. STORM — CỬU THIÊN LÔI LONG (Bespoke Raijin Thunder Dragon for drake.gd!)
# ==============================================================================
def build_storm_dragon():
    reset_scene()
    m_scale = make_pbr_mat("storm_cobalt_scale", "boss_storm", (1, 1, 1, 1), metallic=0.44, roughness=0.38, emit_strength=0.0)
    m_plate = make_pbr_mat("storm_indigo_armor", "boss_storm", (0.78, 0.82, 0.96, 1.0), metallic=0.58, roughness=0.34, emit_strength=0.0)
    m_gold = make_pbr_mat("storm_raijin_gold", "boss_gold", (1, 1, 1, 1), metallic=0.88, roughness=0.22)
    m_glow = make_pbr_mat("storm_glow_plasma", None, (0.56, 0.84, 1.0, 1.0), metallic=0.05, roughness=0.14,
                          emit_rgba=(0.48, 0.72, 1.0, 1.0), emit_strength=2.2)
    m_web = make_pbr_mat("storm_wing_web", None, (0.10, 0.08, 0.22, 1.0), metallic=0.10, roughness=0.48,
                         emit_rgba=(0.24, 0.18, 0.48, 1.0), emit_strength=0.35)
    mats = [m_scale, m_plate, m_gold, m_glow, m_web]

    bones = [
        ("root", None, (0, 0, 0.0), (0, 0, 0.6)),
        ("body", "root", (0, -0.6, 1.85), (0, 1.1, 1.95)),
        ("neck_0", "body", (0, 1.25, 2.15), (0, 2.15, 2.75)),
        ("neck_1", "neck_0", (0, 2.15, 2.75), (0, 3.05, 3.25)),
        ("head", "neck_1", (0, 3.05, 3.25), (0, 4.35, 3.20)),
        ("jaw", "head", (0, 3.20, 2.98), (0, 4.25, 2.82)),
        ("wing_l_0", "body", (-0.70, 0.65, 2.30), (-3.40, 0.25, 3.45)),
        ("wing_l_1", "wing_l_0", (-3.40, 0.25, 3.45), (-6.55, -0.75, 3.05)),
        ("wing_r_0", "body", (0.70, 0.65, 2.30), (3.40, 0.25, 3.45)),
        ("wing_r_1", "wing_r_0", (3.40, 0.25, 3.45), (6.55, -0.75, 3.05)),
        ("tail_0", "body", (0, -1.35, 1.72), (0, -2.85, 1.50)),
        ("tail_1", "tail_0", (0, -2.85, 1.50), (0, -4.35, 1.32)),
        ("tail_2", "tail_1", (0, -4.35, 1.32), (0, -5.80, 1.38)),
        ("leg_l", "body", (-0.68, 0.45, 1.55), (-0.90, 0.55, 0.05)),
        ("leg_r", "body", (0.68, 0.45, 1.55), (0.90, 0.55, 0.05)),
    ]

    arm_data = bpy.data.armatures.new("StormDragon_Arm")
    arm_obj = bpy.data.objects.new("StormDragon_Rig", arm_data)
    bpy.context.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")
    eb_map = {}
    for bname, pname, h, t in bones:
        eb = arm_data.edit_bones.new(bname)
        eb.head = Vector(h)
        eb.tail = Vector(t)
        if pname and pname in eb_map:
            eb.parent = eb_map[pname]
        eb_map[bname] = eb
    bpy.ops.object.mode_set(mode="OBJECT")

    bm_all = bmesh.new()
    vert_weights = []

    def add_part(binding, fn):
        s0 = len(bm_all.verts)
        fn(bm_all)
        bm_all.verts.ensure_lookup_table()
        for vi in range(s0, len(bm_all.verts)):
            v = bm_all.verts[vi]
            vert_weights.append(binding(v.co) if callable(binding) else {binding: 1.0})

    def b_torso(bm):
        loft_tube(bm, [(0, -1.45, 1.68), (0, -0.50, 1.88), (0, 0.55, 2.15), (0, 1.35, 2.22)],
                  [(0.52, 0.48), (0.92, 0.84), (1.02, 0.94), (0.60, 0.56)], 14, 0)
        # Electric Core Reactor Chest
        add_sphere(bm, (0, 0.72, 1.48), (0.48, 0.72, 0.34), 14, 8, 3)
        # Signature Raijin Thunder-Drum Halo Ring floating majestically above back!
        add_ring(bm, (0, 0.35, 3.65), 1.65, 0.065, (0.28, 0, 0), 32, 6, 2)
        for di in range(6):
            a = -1.6 + di * 0.64
            dp = Vector((math.sin(a) * 1.72, 0.35 - math.cos(a) * 0.32, 3.65 + math.cos(a) * 1.65))
            add_cyl(bm, dp + Vector((0, -0.10, 0)), dp + Vector((0, 0.10, 0)), 0.24, 0.24, 12, True, 1)
            add_sphere(bm, dp, (0.14, 0.14, 0.14), 8, 6, 3)
        # Hind legs
        for s in (-1, 1):
            loft_tube(bm, [(s * 0.68, -0.82, 1.62), (s * 1.05, -1.02, 0.85), (s * 0.96, -0.64, 0.06)],
                      [(0.38, 0.40), (0.25, 0.27), (0.18, 0.15)], 10, 1)

    def b_neck(bm):
        loft_tube(bm, [(0, 1.18, 2.12), (0, 1.90, 2.60), (0, 2.60, 3.05), (0, 3.12, 3.25)],
                  [(0.52, 0.50), (0.42, 0.40), (0.36, 0.35), (0.32, 0.32)], 12, 0)
        for y, z in ((1.65, 2.82), (2.25, 3.18), (2.78, 3.45)):
            add_spike(bm, (0, y, z), (0, y - 0.36, z + 0.72), 0.11, 5, 3)

    def b_head(bm):
        loft_tube(bm, [(0, 3.00, 3.25), (0, 3.62, 3.32), (0, 4.30, 3.22), (0, 4.85, 3.14)],
                  [(0.46, 0.40), (0.48, 0.42), (0.30, 0.24), (0.12, 0.12)], 12, 1)
        # 6 Jagged Lightning-Crown Horns + Flowing Eastern-Dragon Thunder Whiskers!
        for s in (-1, 1):
            for hi, (dx, dz, ln) in enumerate(((0.28, 0.26, 1.55), (0.46, 0.12, 1.20), (0.36, -0.08, 0.85))):
                loft_tube(bm, [
                    (s * dx, 3.25, 3.35 + dz),
                    (s * (dx + 0.42), 2.55 - hi * 0.18, 3.65 + dz + 0.38),
                    (s * (dx + 0.72), 1.85 - hi * 0.24, 3.95 + dz + ln * 0.35),
                ], [(0.13, 0.13), (0.08, 0.08), (0.02, 0.02)], 7, 3 if hi == 0 else 2)
            # Electric eyes
            add_sphere(bm, (s * 0.32, 3.72, 3.38), (0.12, 0.18, 0.10), 10, 6, 3)
            # Thunder whiskers
            loft_tube(bm, [(s * 0.24, 4.42, 3.16), (s * 0.78, 4.18, 3.34), (s * 1.25, 3.55, 3.52)],
                      [(0.04, 0.04), (0.028, 0.028), (0.01, 0.01)], 6, 3)

    def b_jaw(bm):
        loft_tube(bm, [(0, 3.15, 2.96), (0, 3.85, 2.88), (0, 4.55, 2.86)], [(0.34, 0.18), (0.24, 0.14), (0.10, 0.09)], 10, 0)
        add_sphere(bm, (0, 3.72, 2.98), (0.24, 0.42, 0.11), 10, 6, 3)

    def b_wing(s, outer):
        def _fn(bm):
            if not outer:
                loft_tube(bm, [(s * 0.70, 0.65, 2.30), (s * 2.15, 0.45, 2.92), (s * 3.40, 0.25, 3.45)],
                          [(0.26, 0.24), (0.20, 0.18), (0.16, 0.16)], 8, 1)
                add_spike(bm, (s * 3.38, 0.30, 3.48), (s * 3.75, 1.05, 3.92), 0.12, 5, 3)
                va = bm.verts.new(Vector((s * 0.72, 0.60, 2.26)))
                vb = bm.verts.new(Vector((s * 3.36, 0.22, 3.42)))
                vc = bm.verts.new(Vector((s * 3.05, -2.05, 2.25)))
                vd = bm.verts.new(Vector((s * 0.72, -1.35, 1.72)))
                f = bm.faces.new((va, vb, vc, vd) if s > 0 else (vd, vc, vb, va))
                f.material_index = 4
            else:
                loft_tube(bm, [(s * 3.40, 0.25, 3.45), (s * 5.05, -0.18, 3.48), (s * 6.65, -0.82, 3.02)],
                          [(0.16, 0.15), (0.11, 0.10), (0.04, 0.04)], 8, 1)
                o = Vector((s * 3.40, 0.25, 3.45))
                tips = [
                    Vector((s * 6.65, -0.82, 3.02)),
                    Vector((s * 5.85, -2.15, 2.55)),
                    Vector((s * 4.55, -2.55, 2.25)),
                    Vector((s * 3.05, -2.05, 2.25)),
                ]
                for ti in range(len(tips)):
                    loft_tube(bm, [o, tips[ti]], [(0.08, 0.08), (0.025, 0.025)], 6, 3 if ti == 0 else 2)
                for ti in range(len(tips) - 1):
                    v0, v1, v2 = bm.verts.new(o), bm.verts.new(tips[ti]), bm.verts.new(tips[ti + 1])
                    f = bm.faces.new((v0, v1, v2) if s > 0 else (v0, v2, v1))
                    f.material_index = 4
        return _fn

    def b_tail(bm):
        loft_tube(bm, [(0, -1.35, 1.72), (0, -2.85, 1.50), (0, -4.35, 1.32), (0, -5.85, 1.38)],
                  [(0.44, 0.42), (0.32, 0.30), (0.20, 0.19), (0.08, 0.08)], 10, 0)
        # Forked Twin Lightning-Blade Tail Fin!
        for s in (-1, 1):
            add_spike(bm, (0, -5.45, 1.36), (s * 0.72, -6.85, 1.62), 0.18, 5, 3)

    def b_leg(s):
        def _fn(bm):
            loft_tube(bm, [(s * 0.68, 0.45, 1.55), (s * 0.94, 0.58, 0.78), (s * 0.90, 0.55, 0.06)],
                      [(0.28, 0.30), (0.20, 0.22), (0.16, 0.14)], 10, 1)
            for c in (-1, 0, 1):
                add_spike(bm, (s * 0.90 + c * 0.12, 0.68, 0.08), (s * 0.90 + c * 0.18, 1.15, 0.04), 0.075, 5, 2)
        return _fn

    add_part("body", b_torso)
    add_part(lambda co: {"neck_0": 1.0} if co.y < 2.2 else {"neck_1": 1.0}, b_neck)
    add_part("head", b_head)
    add_part("jaw", b_jaw)
    add_part("wing_l_0", b_wing(-1.0, False))
    add_part("wing_l_1", b_wing(-1.0, True))
    add_part("wing_r_0", b_wing(1.0, False))
    add_part("wing_r_1", b_wing(1.0, True))
    add_part(lambda co: {"tail_0": 1.0} if co.y > -2.8 else ({"tail_1": 1.0} if co.y > -4.3 else {"tail_2": 1.0}), b_tail)
    add_part("leg_l", b_leg(-1.0))
    add_part("leg_r", b_leg(1.0))

    bmesh.ops.recalc_face_normals(bm_all, faces=bm_all.faces)
    apply_box_uv(bm_all, 0.45)
    mesh = bpy.data.meshes.new("StormDragon_Mesh")
    bm_all.to_mesh(mesh)
    bm_all.free()
    for p in mesh.polygons:
        p.use_smooth = True
    obj = bpy.data.objects.new("StormDragon_Body", mesh)
    bpy.context.collection.objects.link(obj)
    for m in mats:
        obj.data.materials.append(m)
    vg_map = {bn: obj.vertex_groups.new(name=bn) for bn, _, _, _ in bones}
    for vi, wd in enumerate(vert_weights):
        for bn, w in wd.items():
            if w > 0.001 and bn in vg_map:
                vg_map[bn].add([vi], float(w), "REPLACE")
    obj.parent = arm_obj
    obj.modifiers.new(name="Armature", type="ARMATURE").object = arm_obj

    bpy.ops.object.select_all(action="SELECT")
    export_glb(os.path.join(BOSSES_DIR, "storm.glb"))


if __name__ == "__main__":
    build_fox_boss()
    build_duelist_boss()
    build_storm_dragon()
    print("WAVE_7B1_NEW_BOSSES_DONE")
