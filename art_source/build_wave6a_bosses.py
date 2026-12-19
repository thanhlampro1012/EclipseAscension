"""
Wave-6A (Direction 6A-2) — 4 Bespoke Sculpted & Rigged 3D Bosses (Blender 4.3.2)
Generates 4 standalone boss GLBs directly into custom_assets/bosses/:
  1. knight.glb    : KỴ SĨ SA NGÃ — Eclipsed-Crown Dark Paladin (horned greathelm,
                     cracked visor slit, asymmetric fortress/blade pauldrons, solar heart core,
                     UAL1 20 bones + 9 cape spring bones)
  2. construct.glb : KIM GIÁP THẦN CƠ — Gilded Celestial Mecha-Knight (imperial gold/ceramic
                     segmented armor, twin shoulder thruster pylons with plasma rings,
                     jade arc-reactor chest, mecha-samurai V-fin visor, UAL1 + 9 streamer bones)
  3. behemoth.glb  : TINH KHÔNG CỔ THẦN — Colossal Shattered-Planet Rift Titan (Ref #4 style,
                     cracked basalt crust armor, open ribcage with blazing cyan rift core,
                     floating asteroid shoulders, rune monolith helm, UAL1 + 9 mantle bones)
  4. archon.glb    : THÁNH GIẢ THIÊN PHẠT — Seraphic Judgment Archon (alabaster & gold cathedral
                     plate, ornate sun-halo crown behind golden judgment mask, 6 sweeping
                     sculpted golden-crystal Seraph Blade-Wings, UAL1 + 9 cape/wing spring bones)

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


def apply_box_uv(bm, uv_scale=1.8):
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


def make_mat(name, base_rgba, metallic=0.45, roughness=0.32, emit_rgba=None, emit_strength=0.0, tex_prefix=None):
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


def loft_profile(bm, rings, cap_start=True, cap_end=True):
    vr = [[bm.verts.new(Vector(p)) for p in ring] for ring in rings]
    n = len(vr[0])
    for r in range(len(vr) - 1):
        a, b = vr[r], vr[r + 1]
        for i in range(n):
            ni = (i + 1) % n
            try:
                bm.faces.new((a[i], a[ni], b[ni], b[i]))
            except ValueError:
                pass
    if cap_start and n >= 3:
        try:
            bm.faces.new(list(reversed(vr[0])))
        except ValueError:
            pass
    if cap_end and n >= 3:
        try:
            bm.faces.new(vr[-1])
        except ValueError:
            pass


def add_cyl(bm, p0, p1, r0, r1, segs=10, cap=True):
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
    loft_profile(bm, [ra, rb], cap, cap)


def add_box(bm, center, size, rot_euler=(0, 0, 0)):
    m = Matrix.Translation(Vector(center)) @ Euler(rot_euler).to_matrix().to_4x4() @ Matrix.Diagonal((size[0], size[1], size[2], 1.0))
    bmesh.ops.create_cube(bm, size=1.0, matrix=m)


def add_spike(bm, p0, p1, rb, segs=6):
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
            bm.faces.new((bv[i], bv[(i + 1) % segs], tv))
        except ValueError:
            pass
    try:
        bm.faces.new(list(reversed(bv)))
    except ValueError:
        pass


def add_sphere(bm, center, rad_xyz, segs=12, rings=8):
    m = Matrix.Translation(Vector(center)) @ Matrix.Diagonal((rad_xyz[0], rad_xyz[1], rad_xyz[2], 1.0))
    bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=1.0, matrix=m)


def add_ring(bm, center, rad, tube_r, rot=(0, 0, 0), segs=24, t_segs=6):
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
                bm.faces.new((ra[j], ra[nj], rb[nj], rb[j]))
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
    cape_specs = [("cape_l", -0.24, 0.16), ("cape_c", 0.0, 0.19), ("cape_r", 0.24, 0.16)]
    for cname, cx, cy in cape_specs:
        parent_b = upper_ch
        prev_pt = Vector((cx, chest_tail.y + cy, chest_tail.z - 0.04))
        for seg in range(3):
            b = eb.new(f"{cname}_{seg}")
            b.parent = parent_b
            b.head = prev_pt
            nxt = prev_pt + Vector((cx * 0.26, 0.06, -0.40))
            b.tail = nxt
            parent_b = b
            prev_pt = nxt
    bpy.ops.object.mode_set(mode="OBJECT")
    return arm, chest_tail, cape_specs


def build_wave6a_boss(filename, style):
    arm, chest_tail, cape_specs = setup_ual1_with_cape()

    def bh(n):
        b = arm.data.bones.get(n)
        return b.head_local.copy() if b else Vector((0, 0, 1))

    def bt(n):
        b = arm.data.bones.get(n)
        return b.tail_local.copy() if b else Vector((0, 0, 1.2))

    def bm_mid(n, t=0.5):
        return bh(n).lerp(bt(n), t)

    if style == "knight":
        m_plate = make_mat("knight_dark_plate", (0.11, 0.11, 0.17, 1.0), metallic=0.84, roughness=0.24, emit_strength=0.85, tex_prefix="boss_knight")
        m_steel = make_mat("knight_gunmetal", (0.24, 0.24, 0.32, 1.0), metallic=0.88, roughness=0.28, tex_prefix="boss_knight")
        m_gold = make_mat("knight_eclipse_gold", (0.94, 0.72, 0.26, 1.0), metallic=0.92, roughness=0.20, tex_prefix="boss_gold")
        m_cloth = make_mat("knight_abyss_cloak", (0.16, 0.05, 0.11, 1.0), metallic=0.05, roughness=0.80)
        m_glow = make_mat("boss_glow_knight", (1.0, 0.36, 0.18, 1.0), metallic=0.08, roughness=0.14, emit_rgba=(1.0, 0.34, 0.14, 1.0), emit_strength=5.6)
    elif style == "construct":
        m_plate = make_mat("cons_imperial_gold", (0.92, 0.72, 0.28, 1.0), metallic=0.90, roughness=0.18, tex_prefix="boss_gold")
        m_steel = make_mat("cons_ceramic_ivory", (0.86, 0.84, 0.80, 1.0), metallic=0.38, roughness=0.26, emit_strength=0.95, tex_prefix="boss_construct")
        m_gold = make_mat("cons_obsidian_frame", (0.12, 0.14, 0.20, 1.0), metallic=0.86, roughness=0.28, tex_prefix="boss_construct")
        m_cloth = make_mat("cons_crimson_sash", (0.64, 0.10, 0.14, 1.0), metallic=0.14, roughness=0.62)
        m_glow = make_mat("boss_glow_construct", (0.18, 0.96, 0.86, 1.0), metallic=0.08, roughness=0.12, emit_rgba=(0.16, 0.96, 0.88, 1.0), emit_strength=5.8)
    elif style == "behemoth":
        m_plate = make_mat("beh_planet_basalt", (0.14, 0.18, 0.26, 1.0), metallic=0.28, roughness=0.62, emit_strength=1.2, tex_prefix="boss_behemoth")
        m_steel = make_mat("beh_rift_stone", (0.24, 0.36, 0.48, 1.0), metallic=0.24, roughness=0.52, emit_strength=1.1, tex_prefix="boss_behemoth")
        m_gold = make_mat("beh_ancient_slate", (0.09, 0.12, 0.18, 1.0), metallic=0.42, roughness=0.48, tex_prefix="boss_behemoth")
        m_cloth = make_mat("beh_void_shroud", (0.08, 0.14, 0.24, 1.0), metallic=0.10, roughness=0.76)
        m_glow = make_mat("boss_glow_behemoth", (0.18, 0.94, 1.0, 1.0), metallic=0.08, roughness=0.10, emit_rgba=(0.14, 0.92, 1.0, 1.0), emit_strength=6.4)
    else:  # archon
        m_plate = make_mat("arch_alabaster", (0.90, 0.92, 0.98, 1.0), metallic=0.38, roughness=0.22, emit_strength=0.85, tex_prefix="boss_archon")
        m_steel = make_mat("arch_silver_mail", (0.66, 0.74, 0.88, 1.0), metallic=0.84, roughness=0.20, tex_prefix="boss_archon")
        m_gold = make_mat("arch_seraph_gold", (0.98, 0.78, 0.28, 1.0), metallic=0.94, roughness=0.16, tex_prefix="boss_gold")
        m_cloth = make_mat("arch_royal_mantle", (0.14, 0.20, 0.44, 1.0), metallic=0.08, roughness=0.70)
        m_glow = make_mat("boss_glow_archon", (1.0, 0.88, 0.44, 1.0), metallic=0.08, roughness=0.10, emit_rgba=(1.0, 0.84, 0.34, 1.0), emit_strength=6.0)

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

    scale_w = 1.32 if style == "behemoth" else (1.16 if style == "construct" else (1.12 if style == "knight" else 1.06))

    # 1. Pelvis & Armored Tassets
    bm = bmesh.new()
    add_cyl(bm, hips_p + Vector((0, 0, -0.09)), sp1 + Vector((0, 0, 0.05)), 0.16 * scale_w, 0.18 * scale_w, 12)
    for s in (-1, 1):
        for k in range(3):
            add_box(bm, hips_p + Vector((s * (0.17 * scale_w + k * 0.02), -0.05 + k * 0.06, -0.14 - k * 0.03)), (0.14 * scale_w, 0.18, 0.26), (0.12, s * (0.24 + k * 0.18), 0))
    add_box(bm, hips_p + Vector((0, -0.17 * scale_w, -0.20)), (0.19, 0.045, 0.40), (0.14, 0, 0))
    rig_part("BossPelvis", bm, m_plate, [("DEF-hips", 1.0)], smooth=False)

    # 2. Bespoke Torso Cuirass & Back Architecture
    bm = bmesh.new()
    rings = []
    for z_p, rx, ry in [
        (sp1.z, 0.16 * scale_w, 0.13 * scale_w),
        (sp2.z, 0.22 * scale_w, 0.16 * scale_w),
        (sp3.z, 0.27 * scale_w, 0.185 * scale_w),
        (neck_p.z - 0.01, 0.16 * scale_w, 0.135),
    ]:
        rings.append([(rx * math.cos(k * math.tau / 14), ry * math.sin(k * math.tau / 14) + sp2.y, z_p) for k in range(14)])
    loft_profile(bm, rings)

    if style == "knight":
        # Ribbed Gothic dark-paladin breastplate + eclipsed back spikes
        for s in (-1, 1):
            add_box(bm, Vector((s * 0.12, sp3.y - 0.16, sp3.z + 0.01)), (0.17, 0.09, 0.24), (0.12, -s * 0.26, s * 0.16))
            add_spike(bm, sp3 + Vector((s * 0.18, 0.14, 0.08)), sp3 + Vector((s * 0.36, 0.24, 0.36)), 0.045, 5)
    elif style == "construct":
        # Angular layered mecha chest vents + twin golden shoulder thruster pylons!
        for s in (-1, 1):
            add_box(bm, Vector((s * 0.15, sp3.y - 0.17, sp3.z + 0.02)), (0.18, 0.10, 0.22), (0.18, -s * 0.32, s * 0.12))
            pylon_base = sp3 + Vector((s * 0.36, 0.18, 0.12))
            add_box(bm, pylon_base + Vector((s * 0.08, 0.04, 0.24)), (0.14, 0.18, 0.56), (0.22, s * 0.18, -s * 0.16))
            add_spike(bm, pylon_base + Vector((s * 0.14, 0.08, 0.50)), pylon_base + Vector((s * 0.22, 0.14, 0.84)), 0.065, 4)
    elif style == "behemoth":
        # Cracked giant planetary crust ribcage slabs enclosing glowing core!
        for s in (-1, 1):
            for r_i in range(3):
                rz = sp1.z + 0.08 + r_i * 0.12
                add_box(bm, Vector((s * 0.24, sp2.y - 0.16, rz)), (0.16, 0.12, 0.075), (0.12, -s * 0.38, s * 0.22))
            # Jagged floating basalt shoulder monoliths hovering behind back
            add_spike(bm, sp3 + Vector((s * 0.32, 0.22, 0.06)), sp3 + Vector((s * 0.58, 0.34, 0.56)), 0.12, 5)
            add_spike(bm, sp3 + Vector((s * 0.18, 0.26, 0.22)), sp3 + Vector((s * 0.30, 0.40, 0.72)), 0.095, 5)
    else:  # archon
        # Sleek sculpted seraphic cuirass + cathedral gorget collar
        add_cyl(bm, neck_p + Vector((0, 0.01, -0.05)), neck_p + Vector((0, 0.02, 0.06)), 0.21, 0.18, 12)
        for s in (-1, 1):
            add_box(bm, Vector((s * 0.12, sp3.y - 0.15, sp3.z)), (0.15, 0.075, 0.22), (0.08, -s * 0.20, s * 0.10))
    rig_part("BossCuirass", bm, m_plate, [("DEF-spine.002", 0.55), ("DEF-spine.003", 0.45)], smooth=(style != "behemoth"))

    # Gold / Accent Trim & Iconic Back Regalia (Seraph Wings / Thruster Rings / Eclipse Halo)
    bm_g = bmesh.new()
    bm_c = bmesh.new()
    add_cyl(bm_g, Vector((0, hips_p.y, hips_p.z + 0.02)), Vector((0, hips_p.y, hips_p.z + 0.08)), 0.19 * scale_w, 0.19 * scale_w, 12)

    if style == "knight":
        # Cracked Golden Eclipse Ring floating behind Fallen Knight's shoulders + solar heart core
        add_ring(bm_g, sp3 + Vector((0, 0.24, 0.22)), 0.42, 0.022, (0.12, 0.0, 0.0), 24, 6)
        add_sphere(bm_c, Vector((0, sp3.y - 0.20 * scale_w, sp3.z + 0.02)), (0.072, 0.045, 0.095))
    elif style == "construct":
        # Twin glowing plasma rings circling shoulder pylons + hexagonal jade chest arc-reactor!
        for s in (-1, 1):
            add_ring(bm_c, sp3 + Vector((s * 0.48, 0.24, 0.42)), 0.22, 0.018, (0.25, s * 0.35, 0.0), 18, 6)
        add_cyl(bm_c, Vector((0, sp3.y - 0.16 * scale_w, sp3.z + 0.01)), Vector((0, sp3.y - 0.23 * scale_w, sp3.z + 0.01)), 0.088, 0.072, 6)
        add_ring(bm_g, Vector((0, sp3.y - 0.22 * scale_w, sp3.z + 0.01)), 0.10, 0.014, (math.pi * 0.5, 0.0, 0.0), 12, 6)
    elif style == "behemoth":
        # Massive blazing cyan planetary core inside ribcage + orbiting rift crystal halo!
        add_sphere(bm_c, Vector((0, sp2.y - 0.16 * scale_w, sp2.z + 0.06)), (0.14, 0.11, 0.17))
        add_ring(bm_c, sp3 + Vector((0, 0.26, 0.24)), 0.58, 0.024, (0.18, 0.22, 0.0), 24, 6)
        for k in range(6):
            a = k * math.tau / 6.0
            p0 = sp3 + Vector((math.cos(a) * 0.58, 0.26, 0.24 + math.sin(a) * 0.58))
            add_spike(bm_g, p0, p0 + Vector((math.cos(a) * 0.18, 0.04, math.sin(a) * 0.18)), 0.06, 5)
    else:  # archon
        # 6 SWEEPING SERAPHIC GOLDEN-CRYSTAL BLADE WINGS + Giant Celestial Sun-Disc Halo!
        add_ring(bm_g, sp3 + Vector((0, 0.24, 0.36)), 0.54, 0.024, (0.0, 0.0, 0.0), 30, 6)
        add_ring(bm_c, sp3 + Vector((0, 0.26, 0.36)), 0.42, 0.016, (0.0, 0.0, 0.0), 24, 6)
        for s in (-1, 1):
            for w_idx, (w_len, w_z, w_yaw, w_pitch) in enumerate([
                (1.18, 0.26, 0.24, 0.58),
                (0.96, 0.12, 0.34, 0.18),
                (0.76, -0.02, 0.42, -0.22),
            ]):
                base_w = sp3 + Vector((s * 0.20, 0.18, w_z))
                tip_w = base_w + Vector((s * w_len * math.cos(w_pitch), 0.22 + w_idx * 0.08, w_len * math.sin(w_pitch) + 0.18))
                mid_w = base_w.lerp(tip_w, 0.48) + Vector((0, -0.05, 0.12))
                add_cyl(bm_g, base_w, mid_w, 0.042, 0.028, 6)
                add_spike(bm_g, mid_w, tip_w, 0.032, 4)
                # Luminous golden-sapphire seraph feather blades fanning downward from each wing rib!
                for f_k in range(4):
                    u = 0.28 + f_k * 0.20
                    fp = base_w.lerp(tip_w, u)
                    add_spike(bm_c, fp, fp + Vector((s * 0.18, 0.08, -0.34 - f_k * 0.05)), 0.038, 4)
        add_sphere(bm_c, Vector((0, sp3.y - 0.185, sp3.z + 0.02)), (0.068, 0.04, 0.085))

    rig_part("BossGoldTrim", bm_g, m_gold, [("DEF-spine.003", 1.0)], smooth=False)
    rig_part("BossChestCore", bm_c, m_glow, [("DEF-spine.003", 1.0)], smooth=True)

    # 3. Bespoke Head / Crown / Mask
    bm_h, bm_hg, bm_eye = bmesh.new(), bmesh.new(), bmesh.new()
    if style == "knight":
        # Angular Dark Paladin Greathelm + Eclipsed Curved Horns + Slit Visor
        add_sphere(bm_h, head_p, (0.14, 0.155, 0.165))
        add_box(bm_h, head_p + Vector((0, -0.11, -0.04)), (0.145, 0.10, 0.15), (0.16, 0, 0))
        for s in (-1, 1):
            p0 = head_p + Vector((s * 0.10, -0.02, 0.10))
            p1 = head_p + Vector((s * 0.26, 0.06, 0.30))
            p2 = head_p + Vector((s * 0.22, 0.12, 0.48))
            add_cyl(bm_hg, p0, p1, 0.036, 0.024, 7)
            add_spike(bm_hg, p1, p2, 0.024, 6)
        add_box(bm_eye, head_p + Vector((0, -0.165, 0.01)), (0.125, 0.018, 0.022))
    elif style == "construct":
        # Mecha-Samurai Angular Gold Head + Dramatic Golden V-Fin Crest + Twin Cyan Optics
        add_box(bm_h, head_p, (0.23, 0.25, 0.26))
        add_box(bm_hg, head_p + Vector((0, -0.13, -0.05)), (0.15, 0.06, 0.11), (0.12, 0, 0))
        for s in (-1, 1):
            add_spike(bm_h, head_p + Vector((0, -0.14, 0.09)), head_p + Vector((s * 0.34, -0.08, 0.32)), 0.036, 4)
            add_box(bm_eye, head_p + Vector((s * 0.052, -0.145, 0.015)), (0.056, 0.018, 0.024), (0, s * 0.14, -s * 0.16))
    elif style == "behemoth":
        # Faceless Fractured Monolith Stone Head + Vertical Blazing Cyan Rift Eye + Floating Crown Shards
        add_box(bm_h, head_p + Vector((0, 0, 0.04)), (0.26, 0.26, 0.34), (0.06, 0, 0))
        add_box(bm_eye, head_p + Vector((0, -0.145, 0.04)), (0.045, 0.022, 0.22))
        for k in range(5):
            a = -0.9 + k * 0.45
            p0 = head_p + Vector((math.sin(a) * 0.18, 0.02, 0.22))
            add_spike(bm_hg, p0, p0 + Vector((math.sin(a) * 0.14, 0.04, 0.26)), 0.042, 5)
    else:  # archon
        # Serene Golden Judgment Mask + Crown of Sun Spires
        add_sphere(bm_h, head_p, (0.135, 0.145, 0.16))
        add_box(bm_hg, head_p + Vector((0, -0.11, -0.01)), (0.135, 0.06, 0.18))
        for k in range(7):
            a = -1.05 + k * (2.1 / 6.0)
            p0 = head_p + Vector((math.sin(a) * 0.11, -0.03, 0.12))
            add_spike(bm_hg, p0, p0 + Vector((math.sin(a) * 0.16, 0.03, 0.30 - abs(k - 3) * 0.035)), 0.022, 4)
        add_box(bm_eye, head_p + Vector((0, -0.15, 0.02)), (0.115, 0.016, 0.022))

    rig_part("BossHelm", bm_h, m_plate, [("DEF-head", 1.0)], smooth=(style in ("knight", "archon")))
    if len(bm_hg.verts) > 0:
        rig_part("BossHeadGold", bm_hg, m_gold, [("DEF-head", 1.0)], smooth=False)
    else:
        bm_hg.free()
    rig_part("BossVisorGlow", bm_eye, m_glow, [("DEF-head", 1.0)], smooth=False)

    # 4. Arms & Signature Pauldrons
    for side, s in (("L", 1), ("R", -1)):
        ua_h, ua_t = bh(f"DEF-upper_arm.{side}"), bt(f"DEF-upper_arm.{side}")
        fa_h, fa_t = bh(f"DEF-forearm.{side}"), bt(f"DEF-forearm.{side}")
        ha_h, ha_t = bh(f"DEF-hand.{side}"), bt(f"DEF-hand.{side}")

        bm_ua = bmesh.new()
        add_cyl(bm_ua, ua_h, ua_t, 0.084 * scale_w, 0.064 * scale_w, 10)
        p_c = ua_h + Vector((s * 0.05, 0.0, 0.06))
        if style == "knight":
            # Asymmetric dark paladin pauldrons: massive shield-wall on Left, double curved blades on Right!
            if s > 0:
                add_box(bm_ua, p_c + Vector((0.08, 0.0, 0.08)), (0.24, 0.28, 0.24), (0, 0, -0.22))
                add_spike(bm_ua, p_c + Vector((0.14, 0.0, 0.18)), p_c + Vector((0.28, 0.02, 0.44)), 0.055, 5)
            else:
                add_sphere(bm_ua, p_c + Vector((-0.05, 0, 0.04)), (0.18, 0.17, 0.15))
                add_spike(bm_ua, p_c + Vector((-0.08, -0.04, 0.10)), p_c + Vector((-0.26, -0.06, 0.34)), 0.048, 5)
                add_spike(bm_ua, p_c + Vector((-0.08, 0.06, 0.08)), p_c + Vector((-0.24, 0.12, 0.28)), 0.042, 5)
        elif style == "construct":
            # Layered golden mecha shoulder binders
            add_box(bm_ua, p_c + Vector((s * 0.08, 0.0, 0.07)), (0.26, 0.24, 0.18), (0.0, 0.0, -s * 0.28))
            add_box(bm_ua, p_c + Vector((s * 0.14, 0.0, 0.15)), (0.20, 0.16, 0.10), (0.0, 0.0, -s * 0.42))
        elif style == "behemoth":
            # Huge jagged floating planetary rock shoulders!
            add_box(bm_ua, p_c + Vector((s * 0.10, 0.0, 0.10)), (0.30, 0.30, 0.26), (0.18, s * 0.22, -s * 0.18))
            add_spike(bm_ua, p_c + Vector((s * 0.16, 0.0, 0.20)), p_c + Vector((s * 0.36, 0.04, 0.48)), 0.085, 5)
        else:  # archon
            # Sleek cathedral winged-mantle shoulder guards
            add_sphere(bm_ua, p_c + Vector((s * 0.04, 0, 0.04)), (0.17, 0.16, 0.13))
            add_spike(bm_ua, p_c + Vector((s * 0.10, 0.04, 0.08)), p_c + Vector((s * 0.28, 0.08, 0.26)), 0.042, 4)
        rig_part(f"BossUpperArm_{side}", bm_ua, m_plate, [(f"DEF-upper_arm.{side}", 1.0)], smooth=(style == "archon"))

        bm_fa = bmesh.new()
        add_cyl(bm_fa, fa_h, fa_t, 0.068 * scale_w, 0.054 * scale_w, 10)
        add_box(bm_fa, fa_h.lerp(fa_t, 0.45) + Vector((0, 0.055, 0.02)), (0.06, 0.085, 0.22))
        rig_part(f"BossForearm_{side}", bm_fa, m_steel, [(f"DEF-forearm.{side}", 1.0)])

        bm_ha = bmesh.new()
        add_box(bm_ha, ha_h.lerp(ha_t, 0.45), (0.092, 0.072, 0.12))
        rig_part(f"BossHand_{side}", bm_ha, m_plate, [(f"DEF-hand.{side}", 1.0)])

    # 5. Armored Legs & Greaves
    for side, s in (("L", 1), ("R", -1)):
        th_h, th_t = bh(f"DEF-thigh.{side}"), bt(f"DEF-thigh.{side}")
        sh_h, sh_t = bh(f"DEF-shin.{side}"), bt(f"DEF-shin.{side}")
        ft_h, ft_t = bh(f"DEF-foot.{side}"), bt(f"DEF-foot.{side}")

        bm_th = bmesh.new()
        add_cyl(bm_th, th_h, th_t, 0.108 * scale_w, 0.080 * scale_w, 10)
        rig_part(f"BossThigh_{side}", bm_th, m_plate, [(f"DEF-thigh.{side}", 1.0)])

        bm_sh = bmesh.new()
        add_cyl(bm_sh, sh_h, sh_t, 0.086 * scale_w, 0.060 * scale_w, 10)
        add_box(bm_sh, sh_h + Vector((0, -0.09, 0.02)), (0.12, 0.08, 0.16), (0.24, 0, 0))
        rig_part(f"BossGreave_{side}", bm_sh, m_steel, [(f"DEF-shin.{side}", 1.0)])

        bm_ft = bmesh.new()
        add_cyl(bm_ft, ft_h + Vector((0, 0.04, 0.02)), ft_t + Vector((0, -0.08, -0.01)), 0.076, 0.060, 8)
        rig_part(f"BossBoot_{side}", bm_ft, m_plate, [(f"DEF-foot.{side}", 1.0)])

    # 6. Flowing Cape / Streamers weighted to cape_l/c/r_0..2 spring bones!
    bm_cape = bmesh.new()
    cols, rows = 7, 10
    grid = []
    top_z = chest_tail.z - 0.02
    cape_len = 1.36 if style == "archon" else 1.24
    for r in range(rows):
        u = r / float(rows - 1)
        row_v = []
        z = top_z - u * cape_len
        y_back = chest_tail.y + 0.18 + u * 0.25
        half_w = (0.28 if style == "archon" else 0.24) + u * 0.30
        for c in range(cols):
            v = (c / float(cols - 1)) * 2.0 - 1.0
            tatter = -0.14 * abs(math.sin(c * 2.4)) * (u ** 2.0) if style != "archon" else -0.06 * abs(v) * u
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


if __name__ == "__main__":
    build_wave6a_boss("knight.glb", "knight")
    build_wave6a_boss("construct.glb", "construct")
    build_wave6a_boss("behemoth.glb", "behemoth")
    build_wave6a_boss("archon.glb", "archon")
    print("ALL_4_WAVE6A_BOSSES_EXPORTED_OK")
