"""
Wave-4B (Direction K) — High-Detail Rigged 3D Monster Boss Sculpt Builder (Blender 4.3.2)
Generates 3 smooth-sculpted, articulated Skeleton3D monster bosses directly into custom_assets/bosses/:
  1. sky_wyvern.glb : THIÊN LONG BÃO TỐ — 13.5m wingspan storm dragon (sculpted horned head,
                      articulated jaw, 3-bone neck, armored scaled torso, glowing storm sternum,
                      2-joint clawed dragon wings with luminous thunder membranes, 4-bone axe tail)
  2. arachnid.glb   : HẮC NHỆN VỰC THẲM — 6.8m abyssal crystal-armored spider (8 glowing eyes,
                      articulated scythe mandibles, crystalline glowing abdomen, 8 articulated
                      3-joint armored legs [hip/femur/tibia] with razor tips)
  3. eldritch.glb   : HƯ KHÔNG ĐA NHÃN ĐẾ — 6.2m cosmic Ophanim horror (sculpted colossal eye
                      with layered iris/pupil, 3 ornate ringed Ophanim halos inlaid with 12 glowing
                      eyes, crown spikes, and 8 multi-joint organic writhing tentacles)

Blender -> glTF (export_yup=True) mapping:
  Blender +X -> Godot +X (Right)
  Blender +Y -> Godot -Z (Forward)
  Blender +Z -> Godot +Y (Up)

100% original procedural 3D art (CC0 / Original Project Asset).
"""
import bpy
import bmesh
import math
import os
import hashlib
from mathutils import Euler, Matrix, Vector

BOSSES_DIR = r"d:\GITHUB\EclipseAscension\custom_assets\bosses"
TEX_DIR = r"d:\GITHUB\EclipseAscension\_temp\pbr_tex"


def apply_box_uv(bm, uv_scale=0.45):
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


def make_mat(name, base_rgba, metallic=0.25, roughness=0.42, emit_rgba=None, emit_strength=0.0, tex_prefix=None):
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


def loft_tube(bm, points, radii_xy, segs=12, mat_idx=0, cap_start=True, cap_end=True, twist=0.0):
    """Loft a smooth organic tube along 3D spine points with elliptical (rx, rz) cross-sections."""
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
        t_ang = twist * float(idx) / max(1, n_pts - 1)
        for s in range(segs):
            a = s * math.tau / segs + t_ang
            ca, sa = math.cos(a), math.sin(a)
            pos = p + right * (ca * rx) + up_o * (sa * rz)
            ring.append(bm.verts.new(pos))
        rings.append(ring)

    faces = []
    for r in range(n_pts - 1):
        a = rings[r]
        b = rings[r + 1]
        for s in range(segs):
            ns = (s + 1) % segs
            try:
                f = bm.faces.new((a[s], a[ns], b[ns], b[s]))
                f.material_index = mat_idx
                faces.append(f)
            except ValueError:
                pass
    if cap_start and len(rings[0]) >= 3:
        try:
            f = bm.faces.new(list(reversed(rings[0])))
            f.material_index = mat_idx
        except ValueError:
            pass
    if cap_end and len(rings[-1]) >= 3:
        try:
            f = bm.faces.new(rings[-1])
            f.material_index = mat_idx
        except ValueError:
            pass
    return rings


def add_spike(bm, base_p, tip_p, r_base, segs=6, mat_idx=0):
    v0 = Vector(base_p)
    v1 = Vector(tip_p)
    axis = v1 - v0
    if axis.length < 1e-5:
        return []
    z_d = axis.normalized()
    up = Vector((0, 0, 1)) if abs(z_d.z) < 0.92 else Vector((1, 0, 0))
    x_d = up.cross(z_d).normalized()
    y_d = z_d.cross(x_d).normalized()
    base_v = []
    for i in range(segs):
        a = i * math.tau / segs
        base_v.append(bm.verts.new(v0 + (x_d * math.cos(a) + y_d * math.sin(a)) * r_base))
    tip_v = bm.verts.new(v1)
    for i in range(segs):
        ni = (i + 1) % segs
        try:
            f = bm.faces.new((base_v[i], base_v[ni], tip_v))
            f.material_index = mat_idx
        except ValueError:
            pass
    try:
        fb = bm.faces.new(list(reversed(base_v)))
        fb.material_index = mat_idx
    except ValueError:
        pass
    return base_v + [tip_v]


def add_sphere(bm, center, radius_xyz, segs=16, rings=10, mat_idx=0):
    m = Matrix.Translation(Vector(center)) @ Matrix.Diagonal((radius_xyz[0], radius_xyz[1], radius_xyz[2], 1.0))
    ret = bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=1.0, matrix=m)
    vset = set(ret["verts"])
    for f in bm.faces:
        if all(v in vset for v in f.verts):
            f.material_index = mat_idx
    return ret["verts"]


def add_torus_mesh(bm, center, major_r, minor_r, maj_segs=32, min_segs=10, rot_euler=(0, 0, 0), mat_idx=0):
    rot_m = Euler(rot_euler).to_matrix().to_4x4()
    trans = Matrix.Translation(Vector(center)) @ rot_m
    ring_verts = []
    for i in range(maj_segs):
        a = i * math.tau / maj_segs
        ca, sa = math.cos(a), math.sin(a)
        c_pt = Vector((ca * major_r, sa * major_r, 0.0))
        rad_dir = Vector((ca, sa, 0.0))
        ring = []
        for j in range(min_segs):
            b = j * math.tau / min_segs
            pt = c_pt + rad_dir * (math.cos(b) * minor_r) + Vector((0, 0, math.sin(b) * minor_r))
            ring.append(bm.verts.new(trans @ pt))
        ring_verts.append(ring)
    for i in range(maj_segs):
        ni = (i + 1) % maj_segs
        for j in range(min_segs):
            nj = (j + 1) % min_segs
            try:
                f = bm.faces.new((ring_verts[i][j], ring_verts[ni][j], ring_verts[ni][nj], ring_verts[i][nj]))
                f.material_index = mat_idx
            except ValueError:
                pass
    return [v for r in ring_verts for v in r]


def create_rigged_parts(name, bone_specs, part_builders, materials):
    """
    Build an articulated Armature + single combined multi-material skinned mesh
    where each part_builder adds geometry to its own bmesh and binds cleanly
    to its designated bone (or smooth bone weights!).
    bone_specs: list of (bone_name, parent_name_or_None, head_xyz, tail_xyz)
    part_builders: list of (bone_name_or_weight_fn, builder_fn(bm))
    """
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

    # Build combined mesh with explicit vertex groups!
    bm_all = bmesh.new()
    vert_weights = []  # list of dict[bone_name -> weight]

    for binding, fn in part_builders:
        start_idx = len(bm_all.verts)
        fn(bm_all)
        bm_all.verts.ensure_lookup_table()
        end_idx = len(bm_all.verts)
        for vi in range(start_idx, end_idx):
            v = bm_all.verts[vi]
            if callable(binding):
                vert_weights.append(binding(v.co))
            else:
                vert_weights.append({binding: 1.0})

    bmesh.ops.recalc_face_normals(bm_all, faces=bm_all.faces)
    apply_box_uv(bm_all, 0.45)
    mesh = bpy.data.meshes.new(name + "_Mesh")
    bm_all.to_mesh(mesh)
    bm_all.free()
    for p in mesh.polygons:
        p.use_smooth = True

    obj = bpy.data.objects.new(name + "_Body", mesh)
    bpy.context.collection.objects.link(obj)
    for m in materials:
        obj.data.materials.append(m)

    # Create vertex groups and assign weights
    vg_map = {}
    for bname, _, _, _ in bone_specs:
        vg_map[bname] = obj.vertex_groups.new(name=bname)
    for vi, wdict in enumerate(vert_weights):
        for bn, w in wdict.items():
            if w > 0.001 and bn in vg_map:
                vg_map[bn].add([vi], float(w), "REPLACE")

    obj.parent = arm_obj
    mod = obj.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = arm_obj
    return arm_obj, obj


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


# ==============================================================================
# 1. SKY WYVERN — THIÊN LONG BÃO TỐ (13.5m wingspan sculpted storm dragon)
# ==============================================================================
def build_sky_wyvern():
    reset_scene()
    m_scale = make_mat("wyv_scale", (0.09, 0.16, 0.34, 1.0), metallic=0.38, roughness=0.34, emit_strength=1.1, tex_prefix="boss_storm")
    m_belly = make_mat("wyv_belly", (0.14, 0.25, 0.44, 1.0), metallic=0.22, roughness=0.45, tex_prefix="boss_storm")
    m_gold = make_mat("wyv_gold", (0.88, 0.68, 0.28, 1.0), metallic=0.78, roughness=0.26, tex_prefix="boss_gold")
    m_glow = make_mat("wyv_glow_core", (0.28, 0.94, 1.0, 1.0), metallic=0.1, roughness=0.2, emit_rgba=(0.25, 0.92, 1.0, 1.0), emit_strength=4.5)
    m_web = make_mat("wyv_wing_web", (0.07, 0.22, 0.46, 1.0), metallic=0.15, roughness=0.42, emit_rgba=(0.14, 0.72, 1.0, 1.0), emit_strength=1.35)
    mats = [m_scale, m_belly, m_gold, m_glow, m_web]

    # Forward in Blender is +Y, Up is +Z! Body centered at Z=0 (monstrosities lifts root/body dynamically)
    bones = [
        ("root", None, (0, 0, -0.5), (0, 0, 0.0)),
        ("body", "root", (0, -0.6, 0.0), (0, 0.9, 0.0)),
        ("neck_0", "body", (0, 1.15, 0.15), (0, 1.95, 0.52)),
        ("neck_1", "neck_0", (0, 1.95, 0.52), (0, 2.75, 0.86)),
        ("neck_2", "neck_1", (0, 2.75, 0.86), (0, 3.45, 1.02)),
        ("head", "neck_2", (0, 3.45, 1.02), (0, 4.55, 0.95)),
        ("jaw", "head", (0, 3.58, 0.82), (0, 4.42, 0.62)),
        ("wing_l_0", "body", (-0.65, 0.55, 0.35), (-3.45, 0.15, 1.15)),
        ("wing_l_1", "wing_l_0", (-3.45, 0.15, 1.15), (-6.85, -0.75, 0.85)),
        ("wing_r_0", "body", (0.65, 0.55, 0.35), (3.45, 0.15, 1.15)),
        ("wing_r_1", "wing_r_0", (3.45, 0.15, 1.15), (6.85, -0.75, 0.85)),
        ("tail_0", "body", (0, -1.25, -0.05), (0, -2.55, -0.18)),
        ("tail_1", "tail_0", (0, -2.55, -0.18), (0, -3.85, -0.25)),
        ("tail_2", "tail_1", (0, -3.85, -0.25), (0, -5.05, -0.20)),
        ("tail_3", "tail_2", (0, -5.05, -0.20), (0, -6.25, -0.05)),
    ]

    def build_torso(bm):
        pts = [(0, -1.35, -0.05), (0, -0.85, 0.02), (0, -0.15, 0.10), (0, 0.55, 0.18), (0, 1.18, 0.16)]
        rads = [(0.48, 0.42), (0.78, 0.72), (0.98, 0.92), (0.90, 0.86), (0.56, 0.54)]
        loft_tube(bm, pts, rads, segs=16, mat_idx=0)
        # Luminous Storm Core sternum crystal & golden chest ridge
        add_sphere(bm, (0, 0.62, -0.58), (0.42, 0.72, 0.32), segs=14, rings=8, mat_idx=3)
        add_spike(bm, (0, 0.95, -0.52), (0, 1.48, -0.72), 0.22, 6, mat_idx=2)
        # Dorsal armored spine ridge spikes
        for i in range(6):
            y = -1.05 + i * 0.42
            z = 0.62 + 0.24 * math.sin((i / 5.0) * math.pi)
            add_spike(bm, (0, y, z), (0, y - 0.28, z + 0.58 + 0.18 * (i % 2)), 0.14, 6, mat_idx=2 if i % 2 == 0 else 3)
        # Two muscular hind legs with talons
        for s in (-1.0, 1.0):
            lpts = [(s * 0.58, -0.55, -0.28), (s * 0.92, -0.82, -0.95), (s * 0.85, -0.52, -1.62), (s * 0.88, -0.22, -1.92)]
            lrads = [(0.34, 0.36), (0.24, 0.26), (0.16, 0.18), (0.14, 0.12)]
            loft_tube(bm, lpts, lrads, segs=10, mat_idx=0)
            for c in (-1, 0, 1):
                add_spike(bm, (s * 0.88 + c * 0.14, -0.18, -1.92), (s * 0.88 + c * 0.22, 0.32, -2.18), 0.08, 5, mat_idx=2)

    def build_neck(bm):
        pts = [(0, 1.05, 0.14), (0, 1.55, 0.34), (0, 2.05, 0.56), (0, 2.55, 0.78), (0, 3.05, 0.95), (0, 3.52, 1.02)]
        rads = [(0.52, 0.50), (0.45, 0.44), (0.40, 0.39), (0.37, 0.36), (0.34, 0.34), (0.32, 0.32)]
        loft_tube(bm, pts, rads, segs=14, mat_idx=0)
        for i in range(1, 5):
            p = pts[i]
            add_spike(bm, (0, p[1], p[2] + 0.34), (0, p[1] - 0.25, p[2] + 0.82), 0.11, 5, mat_idx=2)
            # Glowing throat plates
            add_sphere(bm, (0, p[1] + 0.08, p[2] - 0.32), (0.22, 0.20, 0.10), segs=10, rings=6, mat_idx=3)

    def neck_weight(co):
        y = co.y
        if y < 1.65:
            t = max(0.0, min(1.0, (y - 1.10) / 0.55))
            return {"body": 1.0 - t, "neck_0": t}
        elif y < 2.35:
            t = max(0.0, min(1.0, (y - 1.65) / 0.70))
            return {"neck_0": 1.0 - t, "neck_1": t}
        elif y < 3.10:
            t = max(0.0, min(1.0, (y - 2.35) / 0.75))
            return {"neck_1": 1.0 - t, "neck_2": t}
        return {"neck_2": 1.0}

    def build_head(bm):
        # Sculpted angular dragon cranium + armored snout
        pts = [(0, 3.38, 1.02), (0, 3.82, 1.08), (0, 4.35, 1.00), (0, 4.88, 0.90), (0, 5.18, 0.88)]
        rads = [(0.42, 0.38), (0.46, 0.40), (0.34, 0.26), (0.22, 0.18), (0.10, 0.10)]
        loft_tube(bm, pts, rads, segs=12, mat_idx=0)
        # Crown crest & sweeping twin dragon horns
        add_spike(bm, (0, 4.92, 1.02), (0, 5.05, 1.38), 0.09, 5, mat_idx=2)
        for s in (-1.0, 1.0):
            hpts = [(s * 0.26, 3.62, 1.28), (s * 0.55, 3.10, 1.65), (s * 0.92, 2.45, 2.02), (s * 1.15, 1.92, 2.25)]
            hrads = [(0.15, 0.15), (0.12, 0.12), (0.08, 0.08), (0.02, 0.02)]
            loft_tube(bm, hpts, hrads, segs=8, mat_idx=2)
            # Lower cheek horn
            add_spike(bm, (s * 0.36, 3.55, 0.95), (s * 0.78, 3.05, 0.82), 0.10, 5, mat_idx=2)
            # Blazing storm dragon eyes
            add_sphere(bm, (s * 0.32, 4.05, 1.12), (0.12, 0.18, 0.10), segs=10, rings=6, mat_idx=3)
            # Upper fangs
            for fy in (4.35, 4.68):
                add_spike(bm, (s * 0.20, fy, 0.84), (s * 0.19, fy + 0.04, 0.64), 0.045, 5, mat_idx=2)

    def build_jaw(bm):
        pts = [(0, 3.55, 0.78), (0, 4.05, 0.70), (0, 4.58, 0.65), (0, 4.92, 0.68)]
        rads = [(0.34, 0.18), (0.28, 0.15), (0.20, 0.12), (0.09, 0.08)]
        loft_tube(bm, pts, rads, segs=10, mat_idx=1)
        add_spike(bm, (0, 4.72, 0.62), (0, 4.62, 0.38), 0.08, 5, mat_idx=2)
        for s in (-1.0, 1.0):
            add_spike(bm, (s * 0.18, 4.48, 0.72), (s * 0.18, 4.50, 0.90), 0.04, 5, mat_idx=2)

    def build_wing(side_sign, is_outer):
        s = side_sign
        def _fn(bm):
            if not is_outer:
                # Inner wing arm + thumb claw + inner luminous membrane
                arm = [(s * 0.62, 0.55, 0.35), (s * 2.05, 0.42, 0.82), (s * 3.45, 0.15, 1.15)]
                loft_tube(bm, arm, [(0.24, 0.22), (0.19, 0.18), (0.16, 0.15)], segs=10, mat_idx=0)
                add_spike(bm, (s * 3.42, 0.22, 1.18), (s * 3.62, 0.85, 1.48), 0.11, 6, mat_idx=2)
                # Inner wing membrane (double-sided thin sculpted web)
                v_a = bm.verts.new(Vector((s * 0.65, 0.48, 0.32)))
                v_b = bm.verts.new(Vector((s * 3.42, 0.12, 1.12)))
                v_c = bm.verts.new(Vector((s * 3.15, -2.25, 0.25)))
                v_d = bm.verts.new(Vector((s * 0.68, -1.35, -0.05)))
                f1 = bm.faces.new((v_a, v_b, v_c, v_d) if s > 0 else (v_d, v_c, v_b, v_a))
                f1.material_index = 4
                # Support rib
                loft_tube(bm, [(s * 3.42, 0.12, 1.12), (s * 3.15, -2.25, 0.25)], [(0.08, 0.08), (0.03, 0.03)], segs=6, mat_idx=0)
            else:
                # Outer wing spar + 4 radiating finger spars + sculpted jagged dragon membrane!
                spar = [(s * 3.45, 0.15, 1.15), (s * 5.25, -0.12, 1.25), (s * 6.95, -0.68, 0.85)]
                loft_tube(bm, spar, [(0.16, 0.15), (0.12, 0.11), (0.04, 0.04)], segs=8, mat_idx=0)
                add_spike(bm, (s * 6.85, -0.65, 0.86), (s * 7.45, -0.82, 0.72), 0.07, 5, mat_idx=2)
                origin = Vector((s * 3.45, 0.15, 1.15))
                tips = [
                    Vector((s * 6.95, -0.68, 0.85)),
                    Vector((s * 6.25, -2.15, 0.42)),
                    Vector((s * 4.95, -2.85, 0.12)),
                    Vector((s * 3.15, -2.25, 0.25)),
                ]
                for tip in tips[1:]:
                    mid = origin.lerp(tip, 0.55) + Vector((0, 0, 0.18))
                    loft_tube(bm, [origin, mid, tip], [(0.09, 0.08), (0.06, 0.06), (0.025, 0.025)], segs=6, mat_idx=0)
                for k in range(len(tips) - 1):
                    v0 = bm.verts.new(origin)
                    v1 = bm.verts.new(tips[k])
                    v2 = bm.verts.new(tips[k + 1])
                    f = bm.faces.new((v0, v1, v2) if s > 0 else (v0, v2, v1))
                    f.material_index = 4
        return _fn

    def build_tail(bm):
        pts = [(0, -1.15, -0.05), (0, -2.25, -0.15), (0, -3.45, -0.24), (0, -4.65, -0.22), (0, -5.85, -0.08), (0, -6.55, 0.05)]
        rads = [(0.48, 0.44), (0.36, 0.34), (0.27, 0.25), (0.19, 0.18), (0.12, 0.12), (0.05, 0.05)]
        loft_tube(bm, pts, rads, segs=12, mat_idx=0)
        for i in range(1, 5):
            p = pts[i]
            add_spike(bm, (0, p[1], p[2] + rads[i][1]), (0, p[1] - 0.32, p[2] + rads[i][1] + 0.42), 0.08, 5, mat_idx=2)
        # Blazing tail-axe fin at tip
        for s in (-1.0, 1.0):
            add_spike(bm, (0, -5.75, -0.08), (s * 0.85, -6.42, 0.06), 0.16, 4, mat_idx=3)
        add_spike(bm, (0, -6.15, 0.0), (0, -7.15, 0.14), 0.12, 5, mat_idx=2)

    def tail_weight(co):
        y = co.y
        if y > -2.1:
            t = max(0.0, min(1.0, (-1.20 - y) / 0.90))
            return {"body": 1.0 - t, "tail_0": t}
        elif y > -3.4:
            t = max(0.0, min(1.0, (-2.10 - y) / 1.30))
            return {"tail_0": 1.0 - t, "tail_1": t}
        elif y > -4.8:
            t = max(0.0, min(1.0, (-3.40 - y) / 1.40))
            return {"tail_1": 1.0 - t, "tail_2": t}
        elif y > -5.6:
            t = max(0.0, min(1.0, (-4.80 - y) / 0.80))
            return {"tail_2": 1.0 - t, "tail_3": t}
        return {"tail_3": 1.0}

    parts = [
        ("body", build_torso),
        (neck_weight, build_neck),
        ("head", build_head),
        ("jaw", build_jaw),
        ("wing_l_0", build_wing(-1.0, False)),
        ("wing_l_1", build_wing(-1.0, True)),
        ("wing_r_0", build_wing(1.0, False)),
        ("wing_r_1", build_wing(1.0, True)),
        (tail_weight, build_tail),
    ]
    create_rigged_parts("SkyWyvern", bones, parts, mats)
    export_glb(os.path.join(BOSSES_DIR, "sky_wyvern.glb"))


# ==============================================================================
# 2. ARACHNID — HẮC NHỆN VỰC THẲM (6.8m sculpted crystal-chitin spider)
# ==============================================================================
def build_arachnid():
    reset_scene()
    m_chitin = make_mat("sp_chitin", (0.07, 0.04, 0.12, 1.0), metallic=0.42, roughness=0.28, emit_strength=1.15, tex_prefix="boss_arachnid")
    m_armor = make_mat("sp_armor", (0.16, 0.08, 0.24, 1.0), metallic=0.55, roughness=0.30, tex_prefix="boss_arachnid")
    m_gold = make_mat("sp_gold", (0.85, 0.62, 0.24, 1.0), metallic=0.78, roughness=0.28, tex_prefix="boss_gold")
    m_glow = make_mat("sp_glow_eye", (1.0, 0.14, 0.34, 1.0), metallic=0.05, roughness=0.18, emit_rgba=(1.0, 0.12, 0.34, 1.0), emit_strength=5.2)
    m_void = make_mat("sp_glow_void", (0.72, 0.24, 1.0, 1.0), metallic=0.1, roughness=0.22, emit_rgba=(0.68, 0.22, 1.0, 1.0), emit_strength=4.0)
    mats = [m_chitin, m_armor, m_gold, m_glow, m_void]

    # Body height centered at Z=1.35 so tibia tips rest cleanly near Z=0.0!
    bones = [
        ("root", None, (0, 0, 0.0), (0, 0, 0.6)),
        ("body", "root", (0, -0.3, 1.35), (0, 0.85, 1.35)),
        ("abdomen", "body", (0, -0.55, 1.48), (0, -2.55, 2.05)),
        ("mand_l", "body", (-0.36, 0.92, 1.18), (-0.52, 1.85, 0.85)),
        ("mand_r", "body", (0.36, 0.92, 1.18), (0.52, 1.85, 0.85)),
    ]

    leg_configs = []  # (side, idx, hip_pos, knee_pos, foot_pos)
    y_offs = [0.62, 0.22, -0.18, -0.56]
    y_spread = [1.55, 0.55, -0.55, -1.65]
    for s_name, s in (("l", -1.0), ("r", 1.0)):
        for idx in range(4):
            hip = Vector((s * 0.62, y_offs[idx], 1.32))
            knee = Vector((s * 2.15, y_offs[idx] + y_spread[idx] * 0.55, 2.38 + (0.25 if idx < 2 else 0.0)))
            foot = Vector((s * 3.15, y_offs[idx] + y_spread[idx] * 1.15, 0.04))
            b_hip = f"leg_{s_name}_{idx}_hip"
            b_fem = f"leg_{s_name}_{idx}_fem"
            b_tib = f"leg_{s_name}_{idx}_tib"
            bones.append((b_hip, "body", tuple(hip), tuple(hip.lerp(knee, 0.22))))
            bones.append((b_fem, b_hip, tuple(hip.lerp(knee, 0.22)), tuple(knee)))
            bones.append((b_tib, b_fem, tuple(knee), tuple(foot)))
            leg_configs.append((s_name, s, idx, hip, knee, foot, b_hip, b_fem, b_tib))

    def build_cephalo(bm):
        pts = [(0, -0.62, 1.38), (0, 0.05, 1.42), (0, 0.68, 1.36), (0, 1.15, 1.24)]
        rads = [(0.55, 0.44), (0.86, 0.62), (0.76, 0.54), (0.42, 0.34)]
        loft_tube(bm, pts, rads, segs=16, mat_idx=0)
        # Crown chitin carapace plates + dorsal ridge
        add_sphere(bm, (0, 0.12, 1.72), (0.72, 0.78, 0.34), segs=14, rings=8, mat_idx=1)
        for k in range(3):
            add_spike(bm, (0, -0.25 + k * 0.35, 1.92), (0, -0.45 + k * 0.35, 2.42 - k * 0.1), 0.14, 5, mat_idx=2)
        # 8 Glowing Crimson Arachnid Eyes arranged in menacing twin arcs!
        eye_layout = [
            (-0.18, 1.12, 1.42, 0.11), (0.18, 1.12, 1.42, 0.11),
            (-0.42, 1.02, 1.48, 0.085), (0.42, 1.02, 1.48, 0.085),
            (-0.28, 1.05, 1.62, 0.075), (0.28, 1.05, 1.62, 0.075),
            (-0.56, 0.88, 1.54, 0.065), (0.56, 0.88, 1.54, 0.065),
        ]
        for ex, ey, ez, er in eye_layout:
            add_sphere(bm, (ex, ey, ez), (er, er, er), segs=10, rings=6, mat_idx=3)

    def build_abdomen(bm):
        pts = [(0, -0.52, 1.46), (0, -1.15, 1.82), (0, -1.95, 2.08), (0, -2.75, 1.95), (0, -3.28, 1.62)]
        rads = [(0.42, 0.38), (1.05, 0.92), (1.38, 1.18), (1.05, 0.92), (0.36, 0.32)]
        loft_tube(bm, pts, rads, segs=18, mat_idx=0)
        # Glowing Void Crystal Cluster erupting out of the spider's abdomen!
        crystals = [
            ((0, -1.85, 2.85), (0, -2.25, 4.15), 0.34, 4),
            ((-0.55, -1.75, 2.68), (-1.12, -2.10, 3.68), 0.24, 4),
            ((0.55, -1.75, 2.68), (1.12, -2.10, 3.68), 0.24, 4),
            ((-0.68, -2.35, 2.45), (-1.28, -2.95, 3.18), 0.20, 3),
            ((0.68, -2.35, 2.45), (1.28, -2.95, 3.18), 0.20, 3),
            ((0, -2.58, 2.42), (0, -3.45, 3.15), 0.22, 3),
        ]
        for p0, p1, rb, mi in crystals:
            add_spike(bm, p0, p1, rb, 6, mat_idx=mi)
        # Glowing belly ribs
        for s in (-1.0, 1.0):
            for k in range(3):
                add_sphere(bm, (s * (0.98 - k * 0.12), -1.45 - k * 0.55, 1.88), (0.18, 0.24, 0.16), segs=10, rings=6, mat_idx=4)

    def build_mandible(s):
        def _fn(bm):
            pts = [(s * 0.36, 0.92, 1.18), (s * 0.58, 1.42, 1.05), (s * 0.44, 1.92, 0.85), (s * 0.16, 2.18, 0.72)]
            rads = [(0.20, 0.22), (0.18, 0.20), (0.12, 0.14), (0.03, 0.04)]
            loft_tube(bm, pts, rads, segs=10, mat_idx=1)
            add_spike(bm, (s * 0.46, 1.85, 0.86), (s * 0.08, 2.42, 0.64), 0.10, 5, mat_idx=3)
        return _fn

    parts = [
        ("body", build_cephalo),
        ("abdomen", build_abdomen),
        ("mand_l", build_mandible(-1.0)),
        ("mand_r", build_mandible(1.0)),
    ]

    for s_name, s, idx, hip, knee, foot, b_hip, b_fem, b_tib in leg_configs:
        joint1 = hip.lerp(knee, 0.22)

        def make_hip(p0=hip, p1=joint1):
            def _fn(bm):
                loft_tube(bm, [p0, p1], [(0.22, 0.22), (0.20, 0.20)], segs=8, mat_idx=1)
                add_sphere(bm, p0, (0.24, 0.24, 0.24), segs=10, rings=6, mat_idx=2)
            return _fn

        def make_fem(p0=joint1, p1=knee):
            def _fn(bm):
                mid = p0.lerp(p1, 0.5) + Vector((0, 0, 0.18))
                loft_tube(bm, [p0, mid, p1], [(0.20, 0.20), (0.22, 0.24), (0.17, 0.18)], segs=10, mat_idx=0)
                # Knee armor guard spike
                add_spike(bm, p1, p1 + Vector((s * 0.25, 0.0, 0.48)), 0.14, 5, mat_idx=2)
                add_sphere(bm, mid, (0.16, 0.22, 0.18), segs=8, rings=6, mat_idx=4)
            return _fn

        def make_tib(p0=knee, p1=foot):
            def _fn(bm):
                mid = p0.lerp(p1, 0.45) + Vector((s * 0.28, 0.0, 0.12))
                loft_tube(bm, [p0, mid, p1], [(0.16, 0.16), (0.13, 0.15), (0.035, 0.035)], segs=10, mat_idx=1)
                # Glowing scythe edge along shin
                add_spike(bm, mid, mid + Vector((s * 0.32, 0.0, -0.35)), 0.08, 4, mat_idx=3)
            return _fn

        parts.append((b_hip, make_hip()))
        parts.append((b_fem, make_fem()))
        parts.append((b_tib, make_tib()))

    create_rigged_parts("AbyssArachnid", bones, parts, mats)
    export_glb(os.path.join(BOSSES_DIR, "arachnid.glb"))


# ==============================================================================
# 3. ELDRITCH — HƯ KHÔNG ĐA NHÃN ĐẾ (6.2m sculpted Ophanim Eye + 8 Tentacles)
# ==============================================================================
def build_eldritch():
    reset_scene()
    m_flesh = make_mat("el_void_body", (0.09, 0.04, 0.18, 1.0), metallic=0.28, roughness=0.38, emit_strength=1.1, tex_prefix="boss_eldritch")
    m_gold = make_mat("el_ophanim_gold", (0.90, 0.72, 0.30, 1.0), metallic=0.82, roughness=0.22, tex_prefix="boss_gold")
    m_sclera = make_mat("el_sclera", (0.92, 0.90, 0.98, 1.0), metallic=0.05, roughness=0.15, emit_rgba=(0.55, 0.38, 0.85, 1.0), emit_strength=0.6)
    m_iris = make_mat("el_glow_iris", (1.0, 0.22, 0.58, 1.0), metallic=0.1, roughness=0.12, emit_rgba=(1.0, 0.18, 0.55, 1.0), emit_strength=6.0)
    m_cyan = make_mat("el_glow_cyan", (0.35, 0.92, 1.0, 1.0), metallic=0.1, roughness=0.16, emit_rgba=(0.30, 0.88, 1.0, 1.0), emit_strength=4.5)
    mats = [m_flesh, m_gold, m_sclera, m_iris, m_cyan]

    # Core centered at Z=0 (monstrosities hovers core at Y~2.95)
    bones = [
        ("root", None, (0, 0, -1.0), (0, 0, 0.0)),
        ("core", "root", (0, 0, -0.5), (0, 0, 0.8)),
        ("eye", "core", (0, 0, 0.0), (0, 1.15, 0.0)),
        ("ring_0", "core", (0, 0, 0.0), (0, 0, 1.5)),
        ("ring_1", "core", (0, 0, 0.0), (1.5, 0, 0.0)),
        ("ring_2", "core", (0, 0, 0.0), (0, 1.5, 0.0)),
    ]

    tent_specs = []
    for ti in range(8):
        ang = ti * math.tau / 8.0
        ca, sa = math.cos(ang), math.sin(ang)
        p0 = Vector((ca * 0.72, sa * 0.72, -0.45))
        p1 = Vector((ca * 1.45, sa * 1.45, -1.35))
        p2 = Vector((ca * 2.15, sa * 2.15, -2.25))
        p3 = Vector((ca * 2.65, sa * 2.65, -2.85))
        b0 = f"tent_{ti}_0"
        b1 = f"tent_{ti}_1"
        b2 = f"tent_{ti}_2"
        bones.append((b0, "core", tuple(p0), tuple(p1)))
        bones.append((b1, b0, tuple(p1), tuple(p2)))
        bones.append((b2, b1, tuple(p2), tuple(p3)))
        tent_specs.append((ti, ang, p0, p1, p2, p3, b0, b1, b2))

    def build_core(bm):
        # Sculpted cosmic obsidian mantle cradling the eye
        add_sphere(bm, (0, -0.15, 0.0), (1.12, 1.05, 1.16), segs=20, rings=12, mat_idx=0)
        # Crown of 8 golden cosmic spikes
        for i in range(8):
            a = i * math.tau / 8.0
            ca, sa = math.cos(a), math.sin(a)
            add_spike(bm, (ca * 0.82, sa * 0.82, 0.72), (ca * 1.38, sa * 1.38, 1.92), 0.16, 6, mat_idx=1)
            add_sphere(bm, (ca * 1.06, sa * 1.06, 0.12), (0.14, 0.14, 0.14), segs=8, rings=6, mat_idx=4)

    def build_eye(bm):
        # Colossal forward-gazing (+Y) Ophanim Eye with glowing iris & vertical slit pupil
        add_sphere(bm, (0, 0.42, 0.0), (0.78, 0.78, 0.78), segs=22, rings=14, mat_idx=2)
        add_sphere(bm, (0, 1.06, 0.0), (0.44, 0.22, 0.44), segs=18, rings=10, mat_idx=3)
        add_sphere(bm, (0, 1.24, 0.0), (0.12, 0.12, 0.38), segs=12, rings=8, mat_idx=0)
        add_torus_mesh(bm, (0, 0.88, 0.0), 0.56, 0.08, 24, 8, (math.pi * 0.5, 0, 0), mat_idx=1)

    def build_ring(rad, minor, rot_e, eye_count, eye_mat):
        def _fn(bm):
            add_torus_mesh(bm, (0, 0, 0), rad, minor, 40, 10, rot_e, mat_idx=1)
            add_torus_mesh(bm, (0, 0, 0), rad + minor * 0.85, minor * 0.45, 40, 8, rot_e, mat_idx=0)
            rot_m = Euler(rot_e).to_matrix().to_4x4()
            for k in range(eye_count):
                a = k * math.tau / eye_count
                ca, sa = math.cos(a), math.sin(a)
                pt = rot_m @ Vector((ca * rad, sa * rad, 0.0))
                out = (rot_m @ Vector((ca, sa, 0.0))).normalized()
                add_sphere(bm, pt + out * (minor * 0.7), (0.16, 0.16, 0.16), segs=10, rings=6, mat_idx=eye_mat)
                add_spike(bm, pt + out * minor, pt + out * (minor + 0.36), 0.07, 4, mat_idx=1)
        return _fn

    parts = [
        ("core", build_core),
        ("eye", build_eye),
        ("ring_0", build_ring(1.92, 0.13, (0.35, 0.0, 0.0), 8, 3)),
        ("ring_1", build_ring(2.38, 0.12, (math.pi * 0.5, 0.38, 0.0), 10, 4)),
        ("ring_2", build_ring(2.85, 0.11, (0.25, math.pi * 0.45, 0.4), 12, 3)),
    ]

    for ti, ang, p0, p1, p2, p3, b0, b1, b2 in tent_specs:
        def make_tent(q0=p0, q1=p1, q2=p2, q3=p3, a_t=ang):
            def _fn(bm):
                pts = [
                    q0,
                    q0.lerp(q1, 0.5),
                    q1,
                    q1.lerp(q2, 0.5),
                    q2,
                    q2.lerp(q3, 0.5),
                    q3,
                ]
                rads = [(0.26, 0.26), (0.23, 0.23), (0.19, 0.19), (0.16, 0.16), (0.12, 0.12), (0.08, 0.08), (0.03, 0.03)]
                loft_tube(bm, pts, rads, segs=10, mat_idx=0)
                # Glowing energy nodules & barbs along each tentacle
                for k in (1, 3, 5):
                    add_sphere(bm, pts[k] + Vector((0, 0, -0.08)), (0.10, 0.10, 0.10), segs=8, rings=6, mat_idx=4 if k != 3 else 3)
                add_spike(bm, q2.lerp(q3, 0.65), q3 + (q3 - q2).normalized() * 0.45, 0.07, 5, mat_idx=1)
            return _fn

        def make_tent_weight(q0=p0, q3=p3, bn0=b0, bn1=b1, bn2=b2):
            axis = q3 - q0
            ln2 = max(0.01, axis.length_squared)
            def _w(co):
                u = max(0.0, min(1.0, (co - q0).dot(axis) / ln2))
                if u < 0.38:
                    return {bn0: 1.0}
                elif u < 0.72:
                    t = (u - 0.38) / 0.34
                    return {bn0: 1.0 - t, bn1: t}
                else:
                    t = (u - 0.72) / 0.28
                    return {bn1: 1.0 - t, bn2: t}
            return _w

        parts.append((make_tent_weight(), make_tent()))

    create_rigged_parts("EldritchOphanim", bones, parts, mats)
    export_glb(os.path.join(BOSSES_DIR, "eldritch.glb"))


if __name__ == "__main__":
    build_sky_wyvern()
    build_arachnid()
    build_eldritch()
    print("WAVE4B_MONSTERS_DONE")
