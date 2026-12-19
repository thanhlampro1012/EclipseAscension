"""
Wave-5B (Direction O) — 5 Bespoke Sculpted & Rigged 3D Bosses (Blender 4.3.2)
Generates 5 iconic standalone boss GLBs directly into custom_assets/bosses/:
  1. shogun.glb  : HUYẾT TƯỚNG QUÂN — Crimson Demon Samurai (Kabuto crescent crest, Oni mask,
                   3-tier O-Yoroi pauldrons, Kusazuri skirt plates, UAL1 20 bones + 9 cape spring bones)
  2. kirin.glb   : TUYẾT VƯƠNG (Ref #6 Black Myth: Wukong inspired!) — Ancient Antler-Storm Warlord
                   with 12-branch crackling thunder antlers, crimson tattered mantle, storm-veined armor
                   (UAL1 20 bones + 9 cape spring bones)
  3. titan.glb   : THÁI CỔ THẦN VƯƠNG — Colossal Eclipse Sovereign (7-spike solar crown, twin monolith
                   shoulders, blazing exposed solar core, UAL1 20 bones + 9 cape spring bones)
  4. dragon.glb  : HỎA LONG LÒ RÈN — Sculpted Volcanic Furnace Dragon (15-bone custom dragon rig,
                   molten lava veins, horned obsidian cranium, jagged flame wings, axe tail)
  5. empress.glb : NỮ HOÀNG GƯƠNG THIÊN VĂN — Sculpted Astral Mirror Empress (12-bone custom rig,
                   crystalline gown, astrolabe halo, 6 articulated floating mirror-prism wings)

100% original procedural 3D art (CC0 / Original Project Asset).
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


def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    os.makedirs(BOSSES_DIR, exist_ok=True)


def make_mat(name, base_rgba, metallic=0.3, roughness=0.4, emit_rgba=None, emit_strength=0.0, tex_prefix=None):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = base_rgba
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if tex_prefix:
        for kind, inp, non_col in (("albedo", "Base Color", False), ("rough", "Roughness", True)):
            tp = os.path.join(TEX_DIR, f"{tex_prefix}_{kind}.png")
            if os.path.exists(tp):
                img = bpy.data.images.load(tp, check_existing=True)
                if non_col:
                    img.colorspace_settings.name = "Non-Color"
                img.pack()
                node = nt.nodes.new("ShaderNodeTexImage")
                node.image = img
                nt.links.new(node.outputs["Color"], bsdf.inputs[inp])
        np_p = os.path.join(TEX_DIR, f"{tex_prefix}_normal.png")
        if os.path.exists(np_p):
            img = bpy.data.images.load(np_p, check_existing=True)
            img.colorspace_settings.name = "Non-Color"
            img.pack()
            tn = nt.nodes.new("ShaderNodeTexImage")
            tn.image = img
            nm = nt.nodes.new("ShaderNodeNormalMap")
            nm.inputs["Strength"].default_value = 0.95
            nt.links.new(tn.outputs["Color"], nm.inputs["Color"])
            nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
        em_p = os.path.join(TEX_DIR, f"{tex_prefix}_emit.png")
        if os.path.exists(em_p) and emit_strength > 0.0:
            img = bpy.data.images.load(em_p, check_existing=True)
            img.pack()
            te = nt.nodes.new("ShaderNodeTexImage")
            te.image = img
            if "Emission Color" in bsdf.inputs:
                nt.links.new(te.outputs["Color"], bsdf.inputs["Emission Color"])
                bsdf.inputs["Emission Strength"].default_value = emit_strength
    elif emit_rgba is not None and emit_strength > 0.0:
        if "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = emit_rgba
            bsdf.inputs["Emission Strength"].default_value = emit_strength
        elif "Emission" in bsdf.inputs:
            bsdf.inputs["Emission"].default_value = emit_rgba
    return mat


def add_mesh_obj(name, bm, mat, smooth=True, parent=None):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    apply_box_uv(bm, 1.8)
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
    vert_rings = [[bm.verts.new(Vector(p)) for p in ring] for ring in rings]
    n = len(vert_rings[0])
    for r in range(len(vert_rings) - 1):
        a, b = vert_rings[r], vert_rings[r + 1]
        for i in range(n):
            ni = (i + 1) % n
            try:
                f = bm.faces.new((a[i], a[ni], b[ni], b[i]))
                f.material_index = mat_idx
            except ValueError:
                pass
    if cap_start and n >= 3:
        try:
            f = bm.faces.new(list(reversed(vert_rings[0])))
            f.material_index = mat_idx
        except ValueError:
            pass
    if cap_end and n >= 3:
        try:
            f = bm.faces.new(vert_rings[-1])
            f.material_index = mat_idx
        except ValueError:
            pass


def add_cyl(bm, p0, p1, r0, r1, segs=10, cap=True, mat_idx=0):
    v0, v1 = Vector(p0), Vector(p1)
    axis = v1 - v0
    if axis.length < 1e-5:
        return
    z_d = axis.normalized()
    up = Vector((0, 0, 1)) if abs(z_d.z) < 0.92 else Vector((1, 0, 0))
    x_d = up.cross(z_d).normalized()
    y_d = z_d.cross(x_d).normalized()
    ra, rb = [], []
    for i in range(segs):
        a = i * math.tau / segs
        d = x_d * math.cos(a) + y_d * math.sin(a)
        ra.append(v0 + d * r0)
        rb.append(v1 + d * r1)
    loft_profile(bm, [ra, rb], cap, cap, mat_idx)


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
        fb = bm.faces.new(list(reversed(bv)))
        fb.material_index = mat_idx
    except ValueError:
        pass


def add_sphere(bm, center, rad_xyz, segs=14, rings=8, mat_idx=0):
    m = Matrix.Translation(Vector(center)) @ Matrix.Diagonal((rad_xyz[0], rad_xyz[1], rad_xyz[2], 1.0))
    ret = bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=1.0, matrix=m)
    vset = set(ret["verts"])
    for f in bm.faces:
        if all(v in vset for v in f.verts):
            f.material_index = mat_idx


def loft_tube(bm, points, radii_xy, segs=12, mat_idx=0):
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
    loft_profile(bm, rings, True, True, mat_idx)


def export_glb(filepath):
    bpy.ops.export_scene.gltf(
        filepath=filepath,
        export_format="GLB",
        export_yup=True,
        export_apply=False,
        export_materials="EXPORT",
        export_skins=True,
        export_animations=False,
    )
    h = hashlib.sha256(open(filepath, "rb").read()).hexdigest()
    print(f"EXPORTED {os.path.basename(filepath)} ({os.path.getsize(filepath)} B) SHA256={h}")


def setup_ual1_with_cape():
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
    cape_specs = [("cape_l", -0.22, 0.16), ("cape_c", 0.0, 0.19), ("cape_r", 0.22, 0.16)]
    for cname, cx, cy in cape_specs:
        parent_b = upper_ch
        prev_pt = Vector((cx, chest_tail.y + cy, chest_tail.z - 0.04))
        for seg in range(3):
            b = eb.new(f"{cname}_{seg}")
            b.parent = parent_b
            b.head = prev_pt
            nxt = prev_pt + Vector((cx * 0.24, 0.06, -0.40))
            b.tail = nxt
            parent_b = b
            prev_pt = nxt
    bpy.ops.object.mode_set(mode="OBJECT")
    return arm, chest_tail, cape_specs


def build_humanoid_boss_variant(filename, style):
    arm, chest_tail, cape_specs = setup_ual1_with_cape()

    def bh(n):
        b = arm.data.bones.get(n)
        return b.head_local.copy() if b else Vector((0, 0, 1))

    def bt(n):
        b = arm.data.bones.get(n)
        return b.tail_local.copy() if b else Vector((0, 0, 1.2))

    def bm_mid(n, t=0.5):
        return bh(n).lerp(bt(n), t)

    if style == "shogun":
        m_plate = make_mat("shogun_lacquer", (0.28, 0.03, 0.06, 1.0), metallic=0.68, roughness=0.22, tex_prefix="boss_shogun")
        m_steel = make_mat("shogun_obsidian", (0.10, 0.09, 0.13, 1.0), metallic=0.84, roughness=0.26, tex_prefix="boss_knight")
        m_gold = make_mat("shogun_gold", (0.94, 0.72, 0.22, 1.0), metallic=0.92, roughness=0.20, tex_prefix="boss_gold")
        m_cloth = make_mat("shogun_cape", (0.42, 0.04, 0.09, 1.0), metallic=0.05, roughness=0.76)
        m_glow = make_mat("boss_glow_visor", (1.0, 0.16, 0.28, 1.0), metallic=0.1, roughness=0.14, emit_rgba=(1.0, 0.14, 0.28, 1.0), emit_strength=5.2)
    elif style == "kirin":
        # Ref #6 Black Myth: Wukong — Ancient Antler-Storm Warlord!
        m_plate = make_mat("kirin_bark_armor", (0.14, 0.12, 0.17, 1.0), metallic=0.42, roughness=0.48, emit_strength=1.1, tex_prefix="boss_kirin")
        m_steel = make_mat("kirin_antler_wood", (0.42, 0.29, 0.16, 1.0), metallic=0.20, roughness=0.58, tex_prefix="boss_titan")
        m_gold = make_mat("kirin_gold_trim", (0.82, 0.62, 0.24, 1.0), metallic=0.72, roughness=0.32, tex_prefix="boss_gold")
        m_cloth = make_mat("kirin_crimson_robe", (0.46, 0.05, 0.12, 1.0), metallic=0.04, roughness=0.82)
        m_glow = make_mat("boss_glow_storm", (0.36, 0.88, 1.0, 1.0), metallic=0.1, roughness=0.12, emit_rgba=(0.32, 0.86, 1.0, 1.0), emit_strength=5.5)
    else:  # titan
        m_plate = make_mat("titan_obsidian", (0.11, 0.11, 0.16, 1.0), metallic=0.76, roughness=0.30, emit_strength=1.1, tex_prefix="boss_titan")
        m_steel = make_mat("titan_bronze", (0.36, 0.28, 0.22, 1.0), metallic=0.82, roughness=0.28, tex_prefix="boss_titan")
        m_gold = make_mat("titan_solar_gold", (0.95, 0.74, 0.26, 1.0), metallic=0.90, roughness=0.20, tex_prefix="boss_gold")
        m_cloth = make_mat("titan_mantle", (0.14, 0.07, 0.18, 1.0), metallic=0.08, roughness=0.75)
        m_glow = make_mat("boss_glow_solar", (1.0, 0.44, 0.14, 1.0), metallic=0.1, roughness=0.12, emit_rgba=(1.0, 0.42, 0.12, 1.0), emit_strength=5.8)

    def rig_part(name, bm, mat, weights, smooth=True):
        obj = add_mesh_obj(name, bm, mat, smooth=smooth)
        obj.parent = arm
        mod = obj.modifiers.new(name="Armature", type="ARMATURE")
        mod.object = arm
        vids = [v.index for v in obj.data.vertices]
        for bn, w in weights:
            vg = obj.vertex_groups.new(name=bn)
            vg.add(vids, w, "REPLACE")
        return obj

    hips_p = bh("DEF-hips")
    sp1, sp2, sp3 = bm_mid("DEF-spine.001"), bm_mid("DEF-spine.002"), bm_mid("DEF-spine.003")
    neck_p = bh("DEF-neck")
    head_p = bm_mid("DEF-head", 0.45)

    # 1. Pelvis & Layered Kusazuri / Tassets
    bm = bmesh.new()
    add_cyl(bm, hips_p + Vector((0, 0, -0.09)), sp1 + Vector((0, 0, 0.05)), 0.16, 0.18, 12)
    tasset_n = 4 if style == "shogun" else 2
    for s in (-1, 1):
        for k in range(tasset_n):
            ang_t = s * (0.28 + k * 0.22)
            add_box(bm, hips_p + Vector((s * (0.17 + k * 0.02), -0.05 + k * 0.06, -0.13 - k * 0.03)), (0.14, 0.18, 0.24), (0.12, ang_t, 0))
    add_box(bm, hips_p + Vector((0, -0.16, -0.18)), (0.18, 0.045, 0.36), (0.14, 0, 0))
    rig_part("BossPelvis", bm, m_plate, [("DEF-hips", 1.0)], smooth=False)

    # 2. Sculpted Torso Cuirass (unique silhouette per Boss!)
    bm = bmesh.new()
    scale_w = 1.24 if style == "titan" else (1.16 if style == "kirin" else 1.08)
    rings = []
    for z_p, rx, ry in [
        (sp1.z, 0.16 * scale_w, 0.13 * scale_w),
        (sp2.z, 0.21 * scale_w, 0.155 * scale_w),
        (sp3.z, 0.26 * scale_w, 0.175 * scale_w),
        (neck_p.z - 0.01, 0.16 * scale_w, 0.13),
    ]:
        rings.append([(rx * math.cos(k * math.tau / 14), ry * math.sin(k * math.tau / 14) + sp2.y, z_p) for k in range(14)])
    loft_profile(bm, rings)
    if style == "shogun":
        # Layered horizontal Samurai Do lamellar bands
        for i in range(4):
            zz = sp1.z + 0.06 + i * 0.085
            add_cyl(bm, Vector((0, sp2.y, zz)), Vector((0, sp2.y, zz + 0.055)), 0.225 + i * 0.014, 0.235 + i * 0.014, 12)
    elif style == "kirin":
        # Massive hunched beast fur-ruff & shoulder spines (Ref #6!)
        for i in range(9):
            a = -0.9 + i * 0.225
            b0 = Vector((math.sin(a) * 0.24, sp3.y + math.cos(a) * 0.18, sp3.z + 0.06))
            add_spike(bm, b0, b0 + Vector((math.sin(a) * 0.18, math.cos(a) * 0.14, 0.24 + 0.08 * (i % 2))), 0.055, 6)
    else:  # titan
        # Colossal angled monolith chest slabs
        for s in (-1, 1):
            add_box(bm, Vector((s * 0.16, sp3.y - 0.15, sp3.z)), (0.20, 0.10, 0.26), (0.14, -s * 0.25, s * 0.18))
    rig_part("BossCuirass", bm, m_plate, [("DEF-spine.002", 0.55), ("DEF-spine.003", 0.45)])

    # Gold Trim & Core
    bm_g = bmesh.new()
    add_cyl(bm_g, Vector((0, hips_p.y, hips_p.z + 0.03)), Vector((0, hips_p.y, hips_p.z + 0.085)), 0.185 * scale_w, 0.185 * scale_w, 12)
    if style == "shogun":
        # Massive Samurai Gold Back-Ring (Raijin Drums / Crescent Halo)
        for i in range(16):
            a0, a1 = i * math.tau / 16, (i + 1) * math.tau / 16
            p0 = sp3 + Vector((0.46 * math.cos(a0), 0.22, 0.22 + 0.46 * math.sin(a0)))
            p1 = sp3 + Vector((0.46 * math.cos(a1), 0.22, 0.22 + 0.46 * math.sin(a1)))
            add_cyl(bm_g, p0, p1, 0.018, 0.018, 6, False)
    elif style == "titan":
        # 7-Spike Colossal Solar Crown behind shoulders!
        for k in range(7):
            a = -1.15 + k * (2.30 / 6.0)
            p0 = sp3 + Vector((math.sin(a) * 0.26, 0.18, 0.14 + math.cos(a) * 0.18))
            p1 = p0 + Vector((math.sin(a) * 0.36, 0.06, math.cos(a) * 0.42))
            add_spike(bm_g, p0, p1, 0.045, 5)
    rig_part("BossGoldTrim", bm_g, m_gold, [("DEF-spine.003", 1.0)], smooth=False)

    bm_c = bmesh.new()
    core_r = 0.095 if style == "titan" else 0.062
    add_sphere(bm_c, Vector((0, sp3.y - 0.195 * scale_w, sp3.z)), (core_r, core_r * 0.6, core_r * 1.35))
    rig_part("BossChestCore", bm_c, m_glow, [("DEF-spine.003", 1.0)])

    # 3. Bespoke Head / Kabuto / Ref #6 Wukong Antler Crown / Titan Helm
    bm_h = bmesh.new()
    bm_hg = bmesh.new()
    bm_ant = bmesh.new()
    bm_eye = bmesh.new()

    add_sphere(bm_h, head_p, (0.135, 0.145, 0.155))
    if style == "shogun":
        # Flared Samurai Kabuto neck guard (Shikoro) + Menpo Oni demon face
        add_cyl(bm_h, head_p + Vector((0, 0.02, -0.08)), head_p + Vector((0, 0.01, 0.04)), 0.21, 0.15, 12)
        add_box(bm_h, head_p + Vector((0, -0.12, -0.04)), (0.14, 0.09, 0.13), (0.12, 0, 0))
        # Iconic giant gold Crescent Moon Kuwa-gata crest on forehead!
        for s in (-1, 1):
            c_pts = [
                head_p + Vector((0, -0.13, 0.10)),
                head_p + Vector((s * 0.16, -0.12, 0.18)),
                head_p + Vector((s * 0.30, -0.09, 0.34)),
                head_p + Vector((s * 0.24, -0.07, 0.50)),
            ]
            loft_tube(bm_hg, c_pts, [(0.032, 0.02), (0.038, 0.018), (0.026, 0.014), (0.005, 0.005)], segs=8)
        add_sphere(bm_hg, head_p + Vector((0, -0.14, 0.14)), (0.055, 0.025, 0.055))
        for s in (-1, 1):
            add_box(bm_eye, head_p + Vector((s * 0.046, -0.162, 0.01)), (0.046, 0.016, 0.018), (0, s * 0.20, -s * 0.22))
    elif style == "kirin":
        # Ref #6 Black Myth: Wukong Ancient Beast-God Snout + 12-Branch Crackling Thunder Antlers!
        add_cyl(bm_h, head_p + Vector((0, -0.04, -0.02)), head_p + Vector((0, -0.22, -0.06)), 0.125, 0.075, 10)
        for s in (-1, 1):
            # Main gnarled golden-wood antler trunk sweeping back & upward!
            main_a = [
                head_p + Vector((s * 0.09, -0.02, 0.10)),
                head_p + Vector((s * 0.24, 0.08, 0.26)),
                head_p + Vector((s * 0.42, 0.22, 0.48)),
                head_p + Vector((s * 0.56, 0.34, 0.70)),
            ]
            loft_tube(bm_ant, main_a, [(0.044, 0.044), (0.036, 0.036), (0.024, 0.024), (0.008, 0.008)], segs=7)
            # 5 radiating branches per antler (total 12 dramatic tree-antler tips like Ref #6!)
            branches = [
                (main_a[1], main_a[1] + Vector((s * 0.16, -0.14, 0.22))),
                (main_a[1], main_a[1] + Vector((s * 0.05, 0.16, 0.28))),
                (main_a[2], main_a[2] + Vector((s * 0.24, -0.08, 0.24))),
                (main_a[2], main_a[2] + Vector((s * 0.12, 0.20, 0.26))),
                (main_a[3], main_a[3] + Vector((s * 0.16, 0.12, 0.22))),
            ]
            for b0, b1 in branches:
                add_spike(bm_ant, b0, b1, 0.024, 6)
                # Glowing storm lightning tips!
                add_sphere(bm_eye, b1, (0.024, 0.024, 0.024), segs=6, rings=4)
            add_sphere(bm_eye, head_p + Vector((s * 0.072, -0.155, 0.025)), (0.028, 0.032, 0.024), segs=8, rings=6)
    else:  # titan
        # Colossal Faceless Sovereign Helm + Tall Vertical Solar Crown
        add_box(bm_h, head_p + Vector((0, -0.10, -0.02)), (0.16, 0.12, 0.22))
        for k in range(5):
            ang_c = -0.8 + k * 0.4
            p0 = head_p + Vector((math.sin(ang_c) * 0.12, -0.04, 0.13))
            add_spike(bm_hg, p0, p0 + Vector((math.sin(ang_c) * 0.14, 0.02, 0.34 - abs(k - 2) * 0.05)), 0.032, 5)
        add_box(bm_eye, head_p + Vector((0, -0.165, 0.015)), (0.13, 0.018, 0.028))

    rig_part("BossHelm", bm_h, m_plate, [("DEF-head", 1.0)])
    if len(bm_hg.verts) > 0:
        rig_part("BossHeadGold", bm_hg, m_gold, [("DEF-head", 1.0)])
    else:
        bm_hg.free()
    if len(bm_ant.verts) > 0:
        rig_part("BossAntlers", bm_ant, m_steel, [("DEF-head", 1.0)])
    else:
        bm_ant.free()
    rig_part("BossVisorGlow", bm_eye, m_glow, [("DEF-head", 1.0)])

    # 4. Arms & Iconic Pauldrons
    for side, s in (("L", 1), ("R", -1)):
        ua_h, ua_t = bh(f"DEF-upper_arm.{side}"), bt(f"DEF-upper_arm.{side}")
        fa_h, fa_t = bh(f"DEF-forearm.{side}"), bt(f"DEF-forearm.{side}")
        ha_h, ha_t = bh(f"DEF-hand.{side}"), bt(f"DEF-hand.{side}")

        bm_ua = bmesh.new()
        add_cyl(bm_ua, ua_h, ua_t, 0.082 * scale_w, 0.062 * scale_w, 10)
        p_c = ua_h + Vector((s * 0.05, 0.0, 0.06))
        if style == "shogun":
            # 3-Tier Layered Samurai Sode Shoulder Armor!
            for tier in range(3):
                add_box(bm_ua, p_c + Vector((s * (0.06 + tier * 0.02), 0.0, 0.04 - tier * 0.085)), (0.18, 0.24 - tier * 0.02, 0.065), (0.0, 0.0, -s * 0.25))
        elif style == "kirin":
            # Gnarled storm shoulder pads + upward antler thorns
            add_sphere(bm_ua, p_c, (0.18, 0.16, 0.14))
            add_spike(bm_ua, p_c + Vector((s * 0.08, 0.04, 0.08)), p_c + Vector((s * 0.28, 0.12, 0.34)), 0.048, 6)
        else:  # titan
            # Massive twin monolith temple pauldrons!
            add_box(bm_ua, p_c + Vector((s * 0.06, 0.0, 0.08)), (0.26, 0.26, 0.22), (0.0, 0.0, -s * 0.18))
            add_spike(bm_ua, p_c + Vector((s * 0.12, 0.0, 0.16)), p_c + Vector((s * 0.28, 0.0, 0.42)), 0.06, 5)
        rig_part(f"BossUpperArm_{side}", bm_ua, m_plate, [(f"DEF-upper_arm.{side}", 1.0)], smooth=(style == "kirin"))

        bm_fa = bmesh.new()
        add_cyl(bm_fa, fa_h, fa_t, 0.065 * scale_w, 0.052 * scale_w, 10)
        add_box(bm_fa, fa_h.lerp(fa_t, 0.45) + Vector((0, 0.05, 0.02)), (0.055, 0.08, 0.20))
        rig_part(f"BossForearm_{side}", bm_fa, m_steel, [(f"DEF-forearm.{side}", 1.0)])

        bm_ha = bmesh.new()
        add_box(bm_ha, ha_h.lerp(ha_t, 0.45), (0.088, 0.070, 0.115))
        rig_part(f"BossHand_{side}", bm_ha, m_plate, [(f"DEF-hand.{side}", 1.0)])

    # 5. Armored Legs & Greaves
    for side, s in (("L", 1), ("R", -1)):
        th_h, th_t = bh(f"DEF-thigh.{side}"), bt(f"DEF-thigh.{side}")
        sh_h, sh_t = bh(f"DEF-shin.{side}"), bt(f"DEF-shin.{side}")
        ft_h, ft_t = bh(f"DEF-foot.{side}"), bt(f"DEF-foot.{side}")

        bm_th = bmesh.new()
        add_cyl(bm_th, th_h, th_t, 0.105 * scale_w, 0.078 * scale_w, 10)
        rig_part(f"BossThigh_{side}", bm_th, m_plate, [(f"DEF-thigh.{side}", 1.0)])

        bm_sh = bmesh.new()
        add_cyl(bm_sh, sh_h, sh_t, 0.082 * scale_w, 0.058 * scale_w, 10)
        add_box(bm_sh, sh_h + Vector((0, -0.085, 0.02)), (0.11, 0.075, 0.15), (0.24, 0, 0))
        rig_part(f"BossGreave_{side}", bm_sh, m_steel, [(f"DEF-shin.{side}", 1.0)])

        bm_ft = bmesh.new()
        add_cyl(bm_ft, ft_h + Vector((0, 0.04, 0.02)), ft_t + Vector((0, -0.07, -0.01)), 0.072, 0.058, 8)
        rig_part(f"BossBoot_{side}", bm_ft, m_plate, [(f"DEF-foot.{side}", 1.0)])

    # 6. Flowing Tattered Mantle weighted to cape_l/c/r_0..2 spring bones!
    bm_cape = bmesh.new()
    cols, rows = 7, 10
    grid = []
    top_z = chest_tail.z - 0.02
    cape_len = 1.32 if style == "kirin" else 1.24
    for r in range(rows):
        u = r / float(rows - 1)
        row_v = []
        z = top_z - u * cape_len
        y_back = chest_tail.y + 0.17 + u * 0.24
        half_w = (0.30 if style == "kirin" else 0.25) + u * 0.30
        for c in range(cols):
            v = (c / float(cols - 1)) * 2.0 - 1.0
            tatter = -0.16 * abs(math.sin(c * 2.4)) * (u ** 2.0)
            row_v.append(bm_cape.verts.new((v * half_w, y_back - 0.04 * (v * v), z + tatter)))
        grid.append(row_v)
    for r in range(rows - 1):
        for c in range(cols - 1):
            bm_cape.faces.new((grid[r][c], grid[r][c + 1], grid[r + 1][c + 1], grid[r + 1][c]))
    bmesh.ops.solidify(bm_cape, geom=bm_cape.faces[:] + bm_cape.edges[:] + bm_cape.verts[:], thickness=0.015)
    cape_obj = add_mesh_obj("BossTatteredCape", bm_cape, m_cloth, smooth=True)
    cape_obj.parent = arm
    cmod = cape_obj.modifiers.new(name="Armature", type="ARMATURE")
    cmod.object = arm
    for cname, _, _ in cape_specs:
        for seg in range(3):
            cape_obj.vertex_groups.new(name=f"{cname}_{seg}")
    cape_obj.vertex_groups.new(name="DEF-spine.003")
    for vert in cape_obj.data.vertices:
        u = max(0.0, min(1.0, (top_z - vert.co.z) / (cape_len + 0.05)))
        if u < 0.08:
            cape_obj.vertex_groups["DEF-spine.003"].add([vert.index], 1.0, "REPLACE")
        else:
            chain = "cape_l" if vert.co.x < -0.11 else ("cape_r" if vert.co.x > 0.11 else "cape_c")
            seg = 0 if u < 0.38 else (1 if u < 0.72 else 2)
            cape_obj.vertex_groups[f"{chain}_{seg}"].add([vert.index], 1.0, "REPLACE")

    bpy.ops.object.select_all(action="SELECT")
    export_glb(os.path.join(BOSSES_DIR, filename))


def create_custom_rigged(name, bone_specs, part_builders, materials):
    arm_data = bpy.data.armatures.new(name + "_Arm")
    arm_obj = bpy.data.objects.new(name + "_Rig", arm_data)
    bpy.context.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")
    eb_map = {}
    for bname, pname, h, t in bone_specs:
        eb = arm_data.edit_bones.new(bname)
        eb.head = Vector(h)
        eb.tail = Vector(t)
        if pname and pname in eb_map:
            eb.parent = eb_map[pname]
        eb_map[bname] = eb
    bpy.ops.object.mode_set(mode="OBJECT")

    bm_all = bmesh.new()
    vert_weights = []
    for binding, fn in part_builders:
        s0 = len(bm_all.verts)
        fn(bm_all)
        bm_all.verts.ensure_lookup_table()
        for vi in range(s0, len(bm_all.verts)):
            v = bm_all.verts[vi]
            vert_weights.append(binding(v.co) if callable(binding) else {binding: 1.0})

    bmesh.ops.recalc_face_normals(bm_all, faces=bm_all.faces)
    apply_box_uv(bm_all, 0.55)
    mesh = bpy.data.meshes.new(name + "_Mesh")
    bm_all.to_mesh(mesh)
    bm_all.free()
    for p in mesh.polygons:
        p.use_smooth = True
    obj = bpy.data.objects.new(name + "_Body", mesh)
    bpy.context.collection.objects.link(obj)
    for m in materials:
        obj.data.materials.append(m)
    vg_map = {bn: obj.vertex_groups.new(name=bn) for bn, _, _, _ in bone_specs}
    for vi, wd in enumerate(vert_weights):
        for bn, w in wd.items():
            if w > 0.001 and bn in vg_map:
                vg_map[bn].add([vi], float(w), "REPLACE")
    obj.parent = arm_obj
    mod = obj.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = arm_obj
    return arm_obj, obj


# ==============================================================================
# 4. FURNACE DRAGON — HỎA LONG LÒ RÈN (15-bone Volcanic Molten Dragon)
# ==============================================================================
def build_furnace_dragon():
    reset_scene()
    m_scale = make_mat("drk_obsidian", (0.11, 0.06, 0.08, 1.0), metallic=0.45, roughness=0.36, emit_strength=1.15, tex_prefix="boss_dragon")
    m_plate = make_mat("drk_crimson", (0.28, 0.06, 0.05, 1.0), metallic=0.52, roughness=0.32, emit_strength=0.95, tex_prefix="boss_dragon")
    m_gold = make_mat("drk_brass", (0.86, 0.56, 0.22, 1.0), metallic=0.80, roughness=0.28, tex_prefix="boss_gold")
    m_lava = make_mat("drk_glow_lava", (1.0, 0.32, 0.06, 1.0), metallic=0.05, roughness=0.20, emit_rgba=(1.0, 0.28, 0.04, 1.0), emit_strength=5.4)
    m_web = make_mat("drk_wing_web", (0.24, 0.05, 0.04, 1.0), metallic=0.1, roughness=0.45, emit_rgba=(0.95, 0.24, 0.04, 1.0), emit_strength=1.6)
    mats = [m_scale, m_plate, m_gold, m_lava, m_web]

    bones = [
        ("root", None, (0, 0, 0.0), (0, 0, 0.6)),
        ("body", "root", (0, -0.5, 1.65), (0, 0.9, 1.65)),
        ("neck_0", "body", (0, 1.1, 1.90), (0, 1.85, 2.35)),
        ("neck_1", "neck_0", (0, 1.85, 2.35), (0, 2.55, 2.75)),
        ("head", "neck_1", (0, 2.55, 2.75), (0, 3.65, 2.70)),
        ("jaw", "head", (0, 2.68, 2.52), (0, 3.55, 2.35)),
        ("wing_l_0", "body", (-0.65, 0.55, 2.05), (-2.95, 0.15, 2.95)),
        ("wing_l_1", "wing_l_0", (-2.95, 0.15, 2.95), (-5.45, -0.65, 2.65)),
        ("wing_r_0", "body", (0.65, 0.55, 2.05), (2.95, 0.15, 2.95)),
        ("wing_r_1", "wing_r_0", (2.95, 0.15, 2.95), (5.45, -0.65, 2.65)),
        ("tail_0", "body", (0, -1.15, 1.55), (0, -2.35, 1.30)),
        ("tail_1", "tail_0", (0, -2.35, 1.30), (0, -3.55, 1.05)),
        ("tail_2", "tail_1", (0, -3.55, 1.05), (0, -4.65, 0.95)),
        ("leg_l", "body", (-0.62, 0.35, 1.35), (-0.82, 0.45, 0.05)),
        ("leg_r", "body", (0.62, 0.35, 1.35), (0.82, 0.45, 0.05)),
    ]

    def b_torso(bm):
        loft_tube(bm, [(0, -1.25, 1.52), (0, -0.45, 1.65), (0, 0.45, 1.85), (0, 1.15, 1.92)], [(0.52, 0.48), (0.88, 0.82), (0.96, 0.92), (0.58, 0.54)], 14, 0)
        # Molten Furnace Core Chest!
        add_sphere(bm, (0, 0.65, 1.28), (0.48, 0.68, 0.36), 14, 8, 3)
        for i in range(5):
            y = -0.9 + i * 0.44
            add_spike(bm, (0, y, 2.48), (0, y - 0.25, 3.12 + 0.15 * (i % 2)), 0.15, 6, 3 if i % 2 else 2)
        # Muscular hind haunches planted firmly
        for s in (-1, 1):
            loft_tube(bm, [(s * 0.62, -0.75, 1.48), (s * 0.96, -0.92, 0.78), (s * 0.88, -0.58, 0.06)], [(0.36, 0.38), (0.24, 0.26), (0.18, 0.14)], 10, 1)

    def b_neck(bm):
        loft_tube(bm, [(0, 1.02, 1.88), (0, 1.65, 2.25), (0, 2.25, 2.62), (0, 2.65, 2.76)], [(0.50, 0.48), (0.42, 0.40), (0.36, 0.35), (0.32, 0.32)], 12, 0)
        for y, z in ((1.45, 2.42), (1.95, 2.75), (2.35, 2.95)):
            add_spike(bm, (0, y, z), (0, y - 0.22, z + 0.48), 0.11, 5, 2)
            add_sphere(bm, (0, y + 0.06, z - 0.56), (0.22, 0.18, 0.12), 8, 6, 3)

    def b_head(bm):
        loft_tube(bm, [(0, 2.52, 2.75), (0, 3.05, 2.82), (0, 3.62, 2.72), (0, 4.05, 2.66)], [(0.44, 0.38), (0.46, 0.40), (0.32, 0.24), (0.14, 0.14)], 12, 1)
        for s in (-1, 1):
            loft_tube(bm, [(s * 0.26, 2.72, 3.02), (s * 0.62, 2.22, 3.42), (s * 0.88, 1.72, 3.78)], [(0.15, 0.15), (0.11, 0.11), (0.03, 0.03)], 8, 2)
            add_sphere(bm, (s * 0.30, 3.18, 2.86), (0.11, 0.16, 0.10), 10, 6, 3)

    def b_jaw(bm):
        loft_tube(bm, [(0, 2.65, 2.50), (0, 3.25, 2.42), (0, 3.78, 2.40)], [(0.34, 0.18), (0.24, 0.14), (0.10, 0.09)], 10, 0)
        add_sphere(bm, (0, 3.15, 2.52), (0.22, 0.36, 0.10), 10, 6, 3)

    def b_wing(s, outer):
        def _fn(bm):
            if not outer:
                loft_tube(bm, [(s * 0.65, 0.55, 2.05), (s * 1.85, 0.38, 2.55), (s * 2.95, 0.15, 2.95)], [(0.24, 0.22), (0.18, 0.18), (0.15, 0.15)], 8, 1)
                add_spike(bm, (s * 2.92, 0.22, 2.98), (s * 3.15, 0.85, 3.25), 0.11, 5, 2)
                va = bm.verts.new(Vector((s * 0.68, 0.50, 2.02)))
                vb = bm.verts.new(Vector((s * 2.92, 0.12, 2.92)))
                vc = bm.verts.new(Vector((s * 2.65, -1.75, 1.95)))
                vd = bm.verts.new(Vector((s * 0.68, -1.15, 1.55)))
                f = bm.faces.new((va, vb, vc, vd) if s > 0 else (vd, vc, vb, va))
                f.material_index = 4
            else:
                loft_tube(bm, [(s * 2.95, 0.15, 2.95), (s * 4.25, -0.15, 2.98), (s * 5.55, -0.68, 2.62)], [(0.15, 0.14), (0.11, 0.10), (0.04, 0.04)], 8, 1)
                o = Vector((s * 2.95, 0.15, 2.95))
                tips = [Vector((s * 5.55, -0.68, 2.62)), Vector((s * 4.95, -1.95, 2.15)), Vector((s * 3.85, -2.45, 1.85)), Vector((s * 2.65, -1.75, 1.95))]
                for tp in tips[1:]:
                    loft_tube(bm, [o, o.lerp(tp, 0.5), tp], [(0.08, 0.08), (0.05, 0.05), (0.02, 0.02)], 6, 0)
                for k in range(len(tips) - 1):
                    f = bm.faces.new((bm.verts.new(o), bm.verts.new(tips[k]), bm.verts.new(tips[k + 1])) if s > 0 else (bm.verts.new(o), bm.verts.new(tips[k + 1]), bm.verts.new(tips[k])))
                    f.material_index = 4
        return _fn

    def b_tail(bm):
        pts = [(0, -1.05, 1.52), (0, -2.25, 1.28), (0, -3.45, 1.05), (0, -4.75, 0.96)]
        loft_tube(bm, pts, [(0.44, 0.40), (0.32, 0.30), (0.20, 0.18), (0.08, 0.08)], 10, 0)
        for s in (-1, 1):
            add_spike(bm, (0, -4.35, 0.98), (s * 0.72, -4.95, 1.08), 0.15, 4, 3)

    def b_leg(s):
        def _fn(bm):
            loft_tube(bm, [(s * 0.62, 0.35, 1.45), (s * 0.88, 0.55, 0.78), (s * 0.82, 0.45, 0.06)], [(0.30, 0.30), (0.20, 0.22), (0.16, 0.14)], 10, 1)
            for c in (-1, 0, 1):
                add_spike(bm, (s * 0.82 + c * 0.12, 0.52, 0.08), (s * 0.82 + c * 0.18, 0.95, 0.04), 0.07, 5, 2)
        return _fn

    def t_w(co):
        if co.y > -2.1:
            return {"tail_0": 1.0}
        elif co.y > -3.4:
            return {"tail_1": 1.0}
        return {"tail_2": 1.0}

    parts = [
        ("body", b_torso),
        (lambda co: {"neck_0": 1.0} if co.y < 1.95 else {"neck_1": 1.0}, b_neck),
        ("head", b_head),
        ("jaw", b_jaw),
        ("wing_l_0", b_wing(-1, False)),
        ("wing_l_1", b_wing(-1, True)),
        ("wing_r_0", b_wing(1, False)),
        ("wing_r_1", b_wing(1, True)),
        (t_w, b_tail),
        ("leg_l", b_leg(-1)),
        ("leg_r", b_leg(1)),
    ]
    create_custom_rigged("FurnaceDragon", bones, parts, mats)
    export_glb(os.path.join(BOSSES_DIR, "dragon.glb"))


# ==============================================================================
# 5. ASTRAL MIRROR EMPRESS — NỮ HOÀNG GƯƠNG THIÊN VĂN (12-bone Crystalline Empress)
# ==============================================================================
def build_mirror_empress():
    reset_scene()
    m_gown = make_mat("emp_gown", (0.09, 0.16, 0.32, 1.0), metallic=0.35, roughness=0.28, emit_strength=0.9, tex_prefix="boss_empress")
    m_silver = make_mat("emp_silver", (0.76, 0.88, 0.98, 1.0), metallic=0.88, roughness=0.14, tex_prefix="boss_empress")
    m_gold = make_mat("emp_gold", (0.92, 0.76, 0.36, 1.0), metallic=0.90, roughness=0.20, tex_prefix="boss_gold")
    m_prism = make_mat("emp_glow_prism", (0.36, 0.94, 1.0, 1.0), metallic=0.15, roughness=0.10, emit_rgba=(0.30, 0.92, 1.0, 1.0), emit_strength=5.0)
    mats = [m_gown, m_silver, m_gold, m_prism]

    bones = [
        ("root", None, (0, 0, 0.0), (0, 0, 0.5)),
        ("body", "root", (0, 0, 1.45), (0, 0, 2.35)),
        ("head", "body", (0, 0, 2.42), (0, 0, 2.95)),
        ("skirt", "body", (0, 0, 1.45), (0, 0, 0.12)),
        ("arm_l", "body", (-0.36, 0, 2.25), (-1.15, 0.15, 1.75)),
        ("arm_r", "body", (0.36, 0, 2.25), (1.15, 0.15, 1.75)),
        ("halo", "body", (0, -0.38, 2.65), (0, -0.38, 3.65)),
        ("wing_l_0", "body", (-0.52, -0.25, 2.32), (-1.95, -0.45, 2.95)),
        ("wing_l_1", "body", (-0.58, -0.28, 2.05), (-2.15, -0.42, 2.15)),
        ("wing_l_2", "body", (-0.52, -0.25, 1.78), (-1.75, -0.38, 1.35)),
        ("wing_r_0", "body", (0.52, -0.25, 2.32), (1.95, -0.45, 2.95)),
        ("wing_r_1", "body", (0.58, -0.28, 2.05), (2.15, -0.42, 2.15)),
        ("wing_r_2", "body", (0.52, -0.25, 1.78), (1.75, -0.38, 1.35)),
    ]

    def b_torso(bm):
        loft_tube(bm, [(0, 0, 1.42), (0, 0, 1.78), (0, 0, 2.18), (0, 0, 2.40)], [(0.24, 0.20), (0.20, 0.17), (0.32, 0.24), (0.16, 0.15)], 16, 0)
        add_sphere(bm, (0, 0.24, 2.02), (0.16, 0.08, 0.24), 12, 8, 3)
        # High crystalline imperial collar
        for k in range(5):
            a = -0.95 + k * 0.475
            p0 = Vector((math.sin(a) * 0.26, -math.cos(a) * 0.22, 2.32))
            add_spike(bm, p0, p0 + Vector((math.sin(a) * 0.22, -math.cos(a) * 0.14, 0.42)), 0.055, 5, 1)

    def b_skirt(bm):
        # Sweeping regal faceted ice-silk gown down to ground!
        loft_tube(bm, [(0, 0, 1.45), (0, 0, 1.05), (0, 0, 0.55), (0, 0, 0.08)], [(0.24, 0.22), (0.48, 0.44), (0.78, 0.72), (1.08, 0.96)], 20, 0)
        for i in range(8):
            a = i * math.tau / 8.0
            ca, sa = math.cos(a), math.sin(a)
            add_spike(bm, (ca * 0.42, sa * 0.42, 1.25), (ca * 1.15, sa * 1.15, 0.18), 0.08, 4, 2 if i % 2 == 0 else 1)

    def b_head(bm):
        add_sphere(bm, (0, 0, 2.66), (0.18, 0.20, 0.23), 16, 10, 1)
        # Regal Mirror Crown Tiara + Radiant Eyes
        for k in range(7):
            a = -1.2 + k * 0.4
            p0 = Vector((math.sin(a) * 0.17, math.cos(a) * 0.16, 2.82))
            add_spike(bm, p0, p0 + Vector((math.sin(a) * 0.09, math.cos(a) * 0.05, 0.36 - abs(k - 3) * 0.06)), 0.032, 4, 2)
        for s in (-1, 1):
            add_sphere(bm, (s * 0.068, 0.19, 2.68), (0.032, 0.022, 0.022), 8, 6, 3)

    def b_arm(s):
        def _fn(bm):
            loft_tube(bm, [(s * 0.34, 0, 2.25), (s * 0.78, 0.08, 1.98), (s * 1.18, 0.18, 1.72)], [(0.11, 0.11), (0.09, 0.09), (0.06, 0.06)], 10, 1)
            # Flowing silk sleeve drape & crystal sceptre orb
            add_spike(bm, (s * 0.78, 0.06, 1.92), (s * 0.88, -0.05, 1.15), 0.14, 4, 0)
            add_sphere(bm, (s * 1.26, 0.22, 1.72), (0.14, 0.14, 0.14), 10, 8, 3)
        return _fn

    def b_halo(bm):
        # Twin Astrolabe Mirror Halo Rings behind head/shoulders!
        for rad, th, mi in ((0.92, 0.045, 2), (1.18, 0.03, 3)):
            for i in range(28):
                a0, a1 = i * math.tau / 28, (i + 1) * math.tau / 28
                p0 = Vector((rad * math.cos(a0), -0.38, 2.65 + rad * math.sin(a0)))
                p1 = Vector((rad * math.cos(a1), -0.38, 2.65 + rad * math.sin(a1)))
                add_cyl(bm, p0, p1, th, th, 6, False, mi)
        for k in range(8):
            a = k * math.tau / 8
            p0 = Vector((0.92 * math.cos(a), -0.38, 2.65 + 0.92 * math.sin(a)))
            add_spike(bm, p0, p0 + Vector((0.46 * math.cos(a), 0, 0.46 * math.sin(a))), 0.055, 4, 1)

    def b_mirror_wing(p0, p1):
        def _fn(bm):
            v0, v1 = Vector(p0), Vector(p1)
            mid = v0.lerp(v1, 0.5)
            # Sleek faceted diamond mirror blade wing + glowing edge core!
            loft_tube(bm, [v0, mid, v1], [(0.08, 0.04), (0.24, 0.05), (0.02, 0.02)], 6, 1)
            add_spike(bm, v0.lerp(v1, 0.22), v1 + (v1 - v0).normalized() * 0.25, 0.09, 4, 3)
        return _fn

    parts = [
        ("body", b_torso),
        ("head", b_head),
        ("skirt", b_skirt),
        ("arm_l", b_arm(-1)),
        ("arm_r", b_arm(1)),
        ("halo", b_halo),
        ("wing_l_0", b_mirror_wing((-0.52, -0.25, 2.32), (-2.15, -0.45, 3.05))),
        ("wing_l_1", b_mirror_wing((-0.58, -0.28, 2.05), (-2.35, -0.42, 2.15))),
        ("wing_l_2", b_mirror_wing((-0.52, -0.25, 1.78), (-1.85, -0.38, 1.25))),
        ("wing_r_0", b_mirror_wing((0.52, -0.25, 2.32), (2.15, -0.45, 3.05))),
        ("wing_r_1", b_mirror_wing((0.58, -0.28, 2.05), (2.35, -0.42, 2.15))),
        ("wing_r_2", b_mirror_wing((0.52, -0.25, 1.78), (1.85, -0.38, 1.25))),
    ]
    create_custom_rigged("MirrorEmpress", bones, parts, mats)
    export_glb(os.path.join(BOSSES_DIR, "empress.glb"))


if __name__ == "__main__":
    build_humanoid_boss_variant("shogun.glb", "shogun")
    build_humanoid_boss_variant("kirin.glb", "kirin")
    build_humanoid_boss_variant("titan.glb", "titan")
    build_furnace_dragon()
    build_mirror_empress()
    print("WAVE5B_BOSSES_DONE")
