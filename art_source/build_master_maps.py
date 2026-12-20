"""
Phase 6B — Master High-Craft 7/7 3D Arena Maps Sculptor (Blender 4.3.2)
Rebuilds ALL 7 maps in custom_assets/maps/ (map_0.glb .. map_6.glb) with razor-sharp
architectural landmarks, layered multi-tone foliage canopies (zero flat spheres!),
fluted columns, curved upturned Eastern roofs, multi-ring distant silhouettes,
and distinct luminous focal centerpieces — while keeping R = 25.5m center arena
and South camera side (+Z in Godot / -Y in Blender) 100% open & unobstructed!

100% original procedural 3D art (CC0 / Project Original).
"""
import bpy
import bmesh
import math
import os
import random
import hashlib
from mathutils import Euler, Matrix, Vector

MAPS_DIR = r"d:\GITHUB\EclipseAscension\custom_assets\maps"
TEX_DIR = r"d:\GITHUB\EclipseAscension\_temp\pbr_tex"


def apply_box_uv(bm, uv_scale=0.22):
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
    os.makedirs(MAPS_DIR, exist_ok=True)


def make_mat(name, base_rgba, metallic=0.12, roughness=0.55, emit_rgba=None, emit_strength=0.0, tex_prefix=None, normal_strength=1.05):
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
            nm.inputs["Strength"].default_value = normal_strength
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


def add_mesh_obj(name, bm, mat, smooth=False, pivot=None, uv_scale=0.22):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    apply_box_uv(bm, uv_scale)
    if pivot is not None:
        pv = Vector(pivot)
        for v in bm.verts:
            v.co -= pv
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    if smooth:
        for p in mesh.polygons:
            p.use_smooth = True
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(mat)
    if pivot is not None:
        obj.location = Vector(pivot)
    return obj


def add_box(bm, center, size, rot=(0, 0, 0)):
    m = Matrix.Translation(Vector(center)) @ Euler(rot).to_matrix().to_4x4() @ Matrix.Diagonal((size[0], size[1], size[2], 1.0))
    bmesh.ops.create_cube(bm, size=1.0, matrix=m)


def add_cyl(bm, p0, p1, r0, r1, segs=10):
    v0, v1 = Vector(p0), Vector(p1)
    axis = v1 - v0
    if axis.length < 1e-5:
        return
    z_d = axis.normalized()
    up = Vector((0, 0, 1)) if abs(z_d.z) < 0.92 else Vector((1, 0, 0))
    x_d = up.cross(z_d).normalized()
    y_d = z_d.cross(x_d).normalized()
    ra = [bm.verts.new(v0 + (x_d * math.cos(i * math.tau / segs) + y_d * math.sin(i * math.tau / segs)) * r0) for i in range(segs)]
    rb = [bm.verts.new(v1 + (x_d * math.cos(i * math.tau / segs) + y_d * math.sin(i * math.tau / segs)) * r1) for i in range(segs)]
    for i in range(segs):
        ni = (i + 1) % segs
        try:
            bm.faces.new((ra[i], ra[ni], rb[ni], rb[i]))
        except ValueError:
            pass
    try:
        bm.faces.new(list(reversed(ra)))
        bm.faces.new(rb)
    except ValueError:
        pass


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


def add_ring(bm, center, radius, tube_r, normal_rot=(0, 0, 0), segs=32, tube_segs=6):
    rot_m = Euler(normal_rot).to_matrix()
    c = Vector(center)
    for i in range(segs):
        a0 = i * math.tau / segs
        a1 = (i + 1) * math.tau / segs
        p0 = c + rot_m @ Vector((radius * math.cos(a0), 0.0, radius * math.sin(a0)))
        p1 = c + rot_m @ Vector((radius * math.cos(a1), 0.0, radius * math.sin(a1)))
        add_cyl(bm, p0, p1, tube_r, tube_r, tube_segs)


def add_rock_crag(bm, base_pos, rad, height, rot=(0, 0, 0), rng=None, segs=8):
    if rng is None:
        rng = random.Random(1)
    segs = max(segs, 8)
    rot_m = Euler(rot).to_matrix()
    b = Vector(base_pos)
    levels = [
        (0.0, rad * 1.16),
        (height * 0.24, rad * 1.02),
        (height * 0.52, rad * 0.80),
        (height * 0.78, rad * 0.48),
        (height, rad * 0.14),
    ]
    rings = []
    for lv_i, (z, r) in enumerate(levels):
        ring = []
        for s in range(segs):
            ang = s * math.tau / segs + lv_i * 0.22
            jitter = rng.uniform(0.74, 1.24)
            pt = Vector((r * jitter * math.cos(ang), r * jitter * math.sin(ang), z))
            ring.append(bm.verts.new(b + rot_m @ pt))
        rings.append(ring)
    for lv in range(len(rings) - 1):
        r0, r1 = rings[lv], rings[lv + 1]
        for s in range(segs):
            ns = (s + 1) % segs
            try:
                bm.faces.new((r0[s], r0[ns], r1[ns], r1[s]))
            except ValueError:
                pass
    top_v = bm.verts.new(b + rot_m @ Vector((0, 0, height * 1.06)))
    for s in range(segs):
        try:
            bm.faces.new((rings[-1][s], rings[-1][(s + 1) % segs], top_v))
        except ValueError:
            pass


def make_foliage_card_mat(name, card_filename, tint_rgba=(1.0, 1.0, 1.0, 1.0), emit_rgba=None, emit_strength=0.14, roughness=0.58):
    """Wave-14B: Alpha-cutout painted anime foliage card material (exports glTF alphaMode=MASK, doubleSided=true)."""
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Metallic"].default_value = 0.0
    bsdf.inputs["Roughness"].default_value = roughness
    if hasattr(mat, "blend_method"):
        try:
            mat.blend_method = "CLIP"
        except Exception:
            pass
    if hasattr(mat, "alpha_threshold"):
        try:
            mat.alpha_threshold = 0.45
        except Exception:
            pass
    mat.use_backface_culling = False
    card_path = os.path.join(TEX_DIR, card_filename)
    if os.path.exists(card_path):
        img = bpy.data.images.load(card_path, check_existing=True)
        img.pack()
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = img
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.blend_type = "MULTIPLY"
        mix.inputs["Factor"].default_value = 1.0
        mix.inputs["B"].default_value = tint_rgba
        nt.links.new(tex.outputs["Color"], mix.inputs["A"])
        nt.links.new(mix.outputs["Result"], bsdf.inputs["Base Color"])
        nt.links.new(tex.outputs["Alpha"], bsdf.inputs["Alpha"])
        if emit_rgba is not None and emit_strength > 0.0 and "Emission Color" in bsdf.inputs:
            mix_e = nt.nodes.new("ShaderNodeMix")
            mix_e.data_type = "RGBA"
            mix_e.blend_type = "MULTIPLY"
            mix_e.inputs["Factor"].default_value = 1.0
            mix_e.inputs["B"].default_value = emit_rgba
            nt.links.new(tex.outputs["Color"], mix_e.inputs["A"])
            nt.links.new(mix_e.outputs["Result"], bsdf.inputs["Emission Color"])
            bsdf.inputs["Emission Strength"].default_value = emit_strength
    else:
        bsdf.inputs["Base Color"].default_value = tint_rgba
    return mat


def add_foliage_card_mesh_obj(name, clusters, mat, pivot=(0, 8, 8), cards_per_cluster=14, rng=None, droop=0.0):
    """Wave-14B: Crossed/bent 2-quad foliage cards with spherical outward custom normals for painted anime shading."""
    if rng is None:
        rng = random.Random(1402)
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.verify()
    pv = Vector(pivot)
    vert_normals = []
    for cl_center, rx, ry, rz in clusters:
        c = Vector(cl_center)
        for k in range(cards_per_cluster):
            yaw = (k * 2.399963) + rng.uniform(-0.35, 0.35)
            pitch = rng.uniform(-0.62, 0.58) - droop
            roll = rng.uniform(-0.42, 0.42)
            rad_u = (k / float(max(1, cards_per_cluster))) ** 0.55
            off = Vector((
                math.cos(yaw) * rx * rad_u * rng.uniform(0.32, 0.92),
                math.sin(yaw) * ry * rad_u * rng.uniform(0.32, 0.92),
                rng.uniform(-rz * 0.45, rz * 0.58),
            ))
            pos = c + off
            cw = max(rx, ry) * rng.uniform(0.72, 1.08)
            ch = cw * rng.uniform(0.86, 1.16)
            bend = cw * 0.16
            rot = Euler((pitch, roll, yaw)).to_matrix()
            local_pts = [
                Vector((-cw * 0.5, -bend, -ch * 0.45)),
                Vector((0.0, bend * 0.65, -ch * 0.48)),
                Vector((cw * 0.5, -bend, -ch * 0.45)),
                Vector((-cw * 0.5, -bend * 0.6, ch * 0.52)),
                Vector((0.0, bend, ch * 0.55)),
                Vector((cw * 0.5, -bend * 0.6, ch * 0.52)),
            ]
            uvs = [(0.0, 0.0), (0.5, 0.0), (1.0, 0.0), (0.0, 1.0), (0.5, 1.0), (1.0, 1.0)]
            bvs = []
            for lp in local_pts:
                wp = pos + rot @ lp
                v = bm.verts.new(wp - pv)
                bvs.append(v)
                sp_n = (wp - c)
                sp_n.z += max(rz, 0.6) * 0.55
                if sp_n.length < 1e-4:
                    sp_n = Vector((0.0, 0.0, 1.0))
                vert_normals.append(sp_n.normalized())
            for q_idx, uv_idx in (((0, 1, 4, 3), (0, 1, 4, 3)), ((1, 2, 5, 4), (1, 2, 5, 4))):
                try:
                    f = bm.faces.new(tuple(bvs[i] for i in q_idx))
                    f.smooth = True
                    for loop, ui in zip(f.loops, uv_idx):
                        loop[uv_layer].uv = uvs[ui]
                except ValueError:
                    pass
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    for p in mesh.polygons:
        p.use_smooth = True
    try:
        mesh.normals_split_custom_set_from_vertices(vert_normals)
    except Exception:
        pass
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(mat)
    obj.location = pv
    return obj


def add_foliage_cluster(bm, center, rad_x, rad_y, rad_z, rng):
    """Sculpted crisp faceted anime foliage tuft (3-5 overlapping tilted low-poly leaf plates — ZERO round cotton balls!)."""
    c = Vector(center)
    for k in range(5):
        off = Vector((
            rng.uniform(-rad_x * 0.55, rad_x * 0.55),
            rng.uniform(-rad_y * 0.55, rad_y * 0.55),
            rng.uniform(-rad_z * 0.35, rad_z * 0.45),
        ))
        sx = rad_x * rng.uniform(0.55, 0.92)
        sy = rad_y * rng.uniform(0.55, 0.92)
        sz = rad_z * rng.uniform(0.32, 0.58)
        rot = Euler((rng.uniform(-0.28, 0.28), rng.uniform(-0.28, 0.28), rng.uniform(0, math.tau))).to_matrix().to_4x4()
        m = Matrix.Translation(c + off) @ rot @ Matrix.Diagonal((sx, sy, sz, 1.0))
        bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1.0, matrix=m)


def add_curved_pagoda_roof(bm_roof, bm_gold, center, width, depth, height, yaw=0.0):
    """Authentic solid Eastern tiered pavilion roof with continuous overlapping eaves & seated corner horns (zero air gaps!)."""
    rot_m = Euler((0, 0, yaw)).to_matrix()
    c = Vector(center)
    # 4 continuous overlapping roof tiers (zero vertical gaps between slabs!)
    tiers = [
        (height * 0.14, width, depth, max(0.36, height * 0.34)),
        (height * 0.42, width * 0.84, depth * 0.82, max(0.36, height * 0.34)),
        (height * 0.68, width * 0.66, depth * 0.64, max(0.36, height * 0.32)),
        (height * 0.90, width * 0.46, depth * 0.44, max(0.30, height * 0.28)),
    ]
    for z_off, w, d, th in tiers:
        p = c + rot_m @ Vector((0, 0, z_off))
        add_box(bm_roof, p, (w, d, th), (0, 0, yaw))
    # 4 firmly anchored upturned corner eaves overlapping main lower tier (zero floating planks!)
    for sx in (-1, 1):
        for sy in (-1, 1):
            local_pt = Vector((sx * width * 0.44, sy * depth * 0.44, height * 0.16))
            p = c + rot_m @ local_pt
            horn_rot = (Euler((0, 0, yaw)).to_matrix() @ Euler((-sy * 0.22, sx * 0.22, 0)).to_matrix()).to_euler()
            add_box(bm_roof, p, (width * 0.18, depth * 0.18, max(0.24, height * 0.20)), horn_rot)
            tip = c + rot_m @ Vector((sx * width * 0.50, sy * depth * 0.50, height * 0.34))
            add_spike(bm_gold, p, tip, min(0.16, width * 0.025), 4)
    # Under-eave solid rafters tucked flush beneath the lower roof slab
    for bi in range(-2, 3):
        bx_off = bi * width * 0.18
        add_box(bm_gold, c + rot_m @ Vector((bx_off, 0.0, -0.02)), (min(0.28, width * 0.04), depth * 0.92, min(0.22, height * 0.18)), (0, 0, yaw))
    # Central golden roof ridge beam & twin upturned Shachihoko finials seated directly on top tier
    ridge_z = height * 1.02
    add_box(bm_gold, c + rot_m @ Vector((0, 0, ridge_z)), (width * 0.48, min(0.44, depth * 0.14), min(0.38, height * 0.28)), (0, 0, yaw))
    for sx in (-1, 1):
        fp = c + rot_m @ Vector((sx * width * 0.22, 0, ridge_z + 0.08))
        ft = c + rot_m @ Vector((sx * width * 0.27, 0, ridge_z + min(0.95, height * 0.52)))
        add_spike(bm_gold, fp, ft, min(0.24, width * 0.03), 4)


def add_torii_gate(bm_red, bm_dark, bm_gold, bm_lamp, center, width, height, yaw=0.0):
    """Authentic Japanese Myojin Torii Gate with curved upturned Kasagi top beam, Nuki crossbeam, stone bases & glowing lanterns!"""
    rot_m = Euler((0, 0, yaw)).to_matrix()
    c = Vector(center)
    half = width * 0.5
    col_r = max(0.32, width * 0.055)
    for sx in (-1, 1):
        p_base = c + rot_m @ Vector((sx * half, 0, -0.5))
        p_ped = c + rot_m @ Vector((sx * half, 0, height * 0.14))
        p_top = c + rot_m @ Vector((sx * half * 0.94, 0, height))
        add_cyl(bm_dark, p_base, p_ped, col_r * 1.42, col_r * 1.24, 10)
        add_cyl(bm_red, p_ped, p_top, col_r * 1.08, col_r * 0.88, 12)
        add_cyl(bm_gold, c + rot_m @ Vector((sx * half * 0.95, 0, height * 0.78)), c + rot_m @ Vector((sx * half * 0.95, 0, height * 0.82)), col_r * 1.18, col_r * 1.18, 10)
    # Lower crossbeam (Nuki) projecting past columns
    add_box(bm_red, c + rot_m @ Vector((0, 0, height * 0.78)), (width * 1.32, col_r * 1.15, col_r * 1.32), (0, 0, yaw))
    # Central plaque strut (Gakuzuka) with glowing golden seal
    add_box(bm_dark, c + rot_m @ Vector((0, 0, height * 0.89)), (col_r * 1.8, col_r * 1.35, height * 0.20), (0, 0, yaw))
    add_box(bm_lamp, c + rot_m @ Vector((0, -col_r * 0.75, height * 0.89)), (col_r * 1.15, 0.16, height * 0.13), (0, 0, yaw))
    # Sweeping curved Kasagi + dark tiled roof cap (center + 2 upturned wing tips!)
    add_box(bm_red, c + rot_m @ Vector((0, 0, height)), (width * 1.18, col_r * 1.85, col_r * 1.25), (0, 0, yaw))
    add_box(bm_dark, c + rot_m @ Vector((0, 0, height + col_r * 0.82)), (width * 1.24, col_r * 2.15, col_r * 0.72), (0, 0, yaw))
    for sx in (-1, 1):
        w_rot = (Euler((0, 0, yaw)).to_matrix() @ Euler((0, -sx * 0.26, 0)).to_matrix()).to_euler()
        add_box(bm_red, c + rot_m @ Vector((sx * width * 0.72, 0, height + col_r * 0.55)), (width * 0.36, col_r * 1.85, col_r * 1.18), w_rot)
        add_box(bm_dark, c + rot_m @ Vector((sx * width * 0.75, 0, height + col_r * 1.38)), (width * 0.42, col_r * 2.15, col_r * 0.68), w_rot)
        # Hanging crimson chochin lantern on each side of the gate!
        lp = c + rot_m @ Vector((sx * half * 0.72, -col_r * 0.85, height * 0.64))
        add_cyl(bm_gold, lp + Vector((0, 0, height * 0.14)), lp + Vector((0, 0, 0.55)), 0.05, 0.05, 6)
        add_cyl(bm_lamp, lp - Vector((0, 0, 0.45)), lp + Vector((0, 0, 0.55)), 0.48, 0.48, 10)
        add_cyl(bm_dark, lp + Vector((0, 0, 0.55)), lp + Vector((0, 0, 0.68)), 0.52, 0.32, 10)
        add_cyl(bm_dark, lp - Vector((0, 0, 0.58)), lp - Vector((0, 0, 0.45)), 0.32, 0.52, 10)


def add_fluted_column(bm_stone, bm_trim, cx, cy, height, rad, broken=False, rng=None):
    if rng is None:
        rng = random.Random(7)
    # Stepped classical plinth base
    add_box(bm_stone, (cx, cy, 0.45), (rad * 2.55, rad * 2.55, 0.90))
    add_cyl(bm_trim, (cx, cy, 0.88), (cx, cy, 1.32), rad * 1.24, rad * 1.10, 12)
    # Main fluted shaft (12-sided + vertical ribs!)
    add_cyl(bm_stone, (cx, cy, 1.28), (cx, cy, height), rad * 1.02, rad * 0.88, 12)
    for k in range(6):
        a = k * math.tau / 6.0
        ox, oy = math.cos(a) * rad * 0.92, math.sin(a) * rad * 0.92
        add_cyl(bm_trim, (cx + ox, cy + oy, 1.35), (cx + ox, cy + oy, height * 0.92), rad * 0.12, rad * 0.10, 5)
    # Architectural neck collars
    if height > 6.5:
        add_cyl(bm_trim, (cx, cy, height * 0.52), (cx, cy, height * 0.52 + 0.32), rad * 1.08, rad * 1.08, 12)
    if broken:
        add_rock_crag(bm_stone, (cx, cy, height - 0.5), rad * 0.95, 1.85, (rng.uniform(-0.25, 0.25), rng.uniform(-0.25, 0.25), rng.uniform(0, 3)), rng, 6)
    else:
        add_cyl(bm_trim, (cx, cy, height - 0.25), (cx, cy, height + 0.35), rad * 0.92, rad * 1.28, 12)
        add_box(bm_stone, (cx, cy, height + 0.72), (rad * 2.45, rad * 2.45, 0.76))


def add_fallen_sword_prop(bm_stone, bm_gold, cx, cy, scale_s=1.0, yaw=0.0):
    """Ancient colossal rusted greatsword impaled into arena rim rock (Battlefield Storytelling Prop!)."""
    rot_m = Euler((0.14, 0.08, yaw)).to_matrix()
    c = Vector((cx, cy, 0.0))
    add_box(bm_stone, c + rot_m @ Vector((0, 0, 1.8 * scale_s)), (0.42 * scale_s, 0.12 * scale_s, 3.8 * scale_s), (0.14, 0.08, yaw))
    add_box(bm_gold, c + rot_m @ Vector((0, 0, 3.6 * scale_s)), (1.45 * scale_s, 0.22 * scale_s, 0.24 * scale_s), (0.14, 0.08, yaw))
    add_cyl(bm_gold, c + rot_m @ Vector((0, 0, 3.7 * scale_s)), c + rot_m @ Vector((0, 0, 4.9 * scale_s)), 0.11 * scale_s, 0.14 * scale_s, 8)


def is_south_camera(ang):
    return math.sin(ang) < -0.52


def export_map(filepath):
    bpy.ops.export_scene.gltf(
        filepath=filepath,
        export_format="GLB",
        export_yup=True,
        export_apply=True,
        export_materials="EXPORT",
        export_skins=False,
        export_animations=False,
    )
    h = hashlib.sha256(open(filepath, "rb").read()).hexdigest()
    print(f"EXPORTED {os.path.basename(filepath)} ({os.path.getsize(filepath)} B) SHA256={h}")


# ==============================================================================
# MAP 0: ĐÀI THIÊN VĂN NHẬT THỰC (Golden Eclipse Sky Observatory — Sunset Amber & Royal Slate)
# ==============================================================================
def build_map_0_eclipse_observatory():
    reset_scene()
    rng = random.Random(100)
    m_marble = make_mat("obs_marble", (0.28, 0.34, 0.46, 1.0), metallic=0.18, roughness=0.44, tex_prefix="map_obs_stone")
    m_slate = make_mat("obs_slate", (0.14, 0.18, 0.28, 1.0), metallic=0.24, roughness=0.58, tex_prefix="map_obs_stone")
    m_gold = make_mat("obs_gold", (0.92, 0.70, 0.28, 1.0), metallic=0.88, roughness=0.22, tex_prefix="map_gilded_bronze")
    m_amber = make_mat("obs_amber_fire", (1.0, 0.62, 0.18, 1.0), metallic=0.05, roughness=0.18, emit_rgba=(1.0, 0.56, 0.12, 1.0), emit_strength=2.3)

    bm_m, bm_s, bm_g, bm_a = bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new()

    # 1. Grand North Astronomical Triumphal Arch + Colossal 3-Ring Golden Armillary Sphere!
    for sx in (-6.8, 6.8):
        add_fluted_column(bm_m, bm_g, sx, 27.2, 16.0, 1.45, False, rng)
        add_box(bm_s, (sx, 27.2, 1.2), (4.2, 4.2, 2.4))
        # Blazing sunset brazier obelisks flanking the arch
        add_cyl(bm_g, (sx * 1.42, 25.4, 0.0), (sx * 1.42, 25.4, 3.6), 0.95, 0.62, 8)
        add_spike(bm_a, (sx * 1.42, 25.4, 3.6), (sx * 1.42, 25.4, 6.2), 0.72, 6)
    # Curved Triumphal Arch Lintel
    for k in range(13):
        t = k / 12.0
        a = math.pi * t
        ax = -6.8 * math.cos(a)
        az = 16.0 + 4.8 * math.sin(a)
        add_box(bm_m, (ax, 27.2, az), (2.2, 2.6, 1.7), (0, a - math.pi * 0.5, 0))
        add_box(bm_g, (ax, 25.8, az), (2.2, 0.35, 0.45), (0, a - math.pi * 0.5, 0))
    # Colossal Suspended 3-Ring Golden Armillary Sphere directly behind North Arch (Animated gyro rings!)
    arm_c = (0.0, 44.0, 17.5)
    bm_arm0, bm_arm1, bm_arm2, bm_core = bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new()
    add_ring(bm_arm0, arm_c, 13.5, 0.52, (0.28, 0.0, 0.0), 36, 8)
    add_ring(bm_arm1, arm_c, 10.6, 0.40, (0.0, 0.58, 0.42), 32, 8)
    add_ring(bm_arm2, arm_c, 7.6, 0.24, (-0.36, 0.45, -0.25), 28, 6)
    add_spike(bm_core, (0, 44.0, 17.5), (0, 44.0, 22.8), 1.75, 6)
    add_spike(bm_core, (0, 44.0, 17.5), (0, 44.0, 12.2), 1.75, 6)

    # 2. 10 Sculpted Observatory Clock-Towers & Broken Viaduct Arches around East/West/North
    for i in range(12):
        ang = i * math.tau / 12.0
        if is_south_camera(ang) or abs(ang - math.pi * 0.5) < 0.34:
            continue
        r = 27.6
        x, y = r * math.cos(ang), r * math.sin(ang)
        h = 12.8 if i % 2 == 0 else 8.8
        add_fluted_column(bm_m, bm_g, x, y, h, 1.15, i % 3 == 1, rng)
        if i % 2 == 0:
            # Floating golden astrolabe ring & glowing amber crystal atop every tall spire
            add_ring(bm_g, (x, y, h + 3.0), 2.1, 0.16, (0.35, 0.0, ang), 20, 6)
            add_spike(bm_a, (x, y, h + 2.4), (x, y, h + 4.4), 0.55, 4)
            add_spike(bm_a, (x, y, h + 2.4), (x, y, h + 1.2), 0.55, 4)

    # 3. Low sculpted bronze-trimmed perimeter balustrade (all 360 degrees, keeps South open!)
    for i in range(32):
        a = i * math.tau / 32.0
        x, y = 25.8 * math.cos(a), 25.8 * math.sin(a)
        add_box(bm_s, (x, y, 0.35), (4.4, 1.15, 0.72), (0, 0, a + math.pi * 0.5))
        if i % 2 == 0:
            add_box(bm_g, (x, y, 0.76), (4.2, 0.25, 0.14), (0, 0, a + math.pi * 0.5))
        if not is_south_camera(a) and i in (3, 13, 19, 29):
            add_fallen_sword_prop(bm_m, bm_g, x * 1.06, y * 1.06, 1.15, a)

    # 4. Distant Floating Sky-Islands & Ruined Observatory Citadels (Deep Skyline — Gently Bobbing!)
    bm_isl_s, bm_isl_m, bm_isl_g = bmesh.new(), bmesh.new(), bmesh.new()
    for ix, iy, iz, ir, ih in [(-42, 46, 8, 6.2, 18), (44, 48, 10, 5.8, 16), (-52, 14, 5, 5.0, 14), (54, 16, 6, 5.2, 15)]:
        add_rock_crag(bm_isl_s, (ix, iy, iz - ih), ir, ih, (math.pi, 0, 0), rng, 7)
        add_fluted_column(bm_isl_m, bm_isl_g, ix, iy, iz + 9.5, 1.4, True, rng)
        add_ring(bm_isl_g, (ix, iy, iz + 12.5), 3.4, 0.24, (0.2, 0.3, 0.1), 20, 6)

    # Wave-15D: Astronomical sundial crest on North Arch, broken East/West viaduct arches & floating bronze braziers
    add_ring(bm_g, (0.0, 26.2, 18.8), 3.2, 0.22, (math.pi * 0.5, 0.0, 0.0), 28, 6)
    for tk in range(12):
        ta = tk * math.tau / 12.0
        add_box(bm_g, (2.6 * math.cos(ta), 26.1, 18.8 + 2.6 * math.sin(ta)), (0.95, 0.22, 0.16), (0.0, ta, 0.0))
    for side_v in (-1, 1):
        for va in (0.12, 0.48):
            a0 = va if side_v > 0 else (math.pi - va)
            x0, y0 = 27.6 * math.cos(a0), 27.6 * math.sin(a0)
            a1 = (va + 0.34) if side_v > 0 else (math.pi - va - 0.34)
            x1, y1 = 27.6 * math.cos(a1), 27.6 * math.sin(a1)
            mx, my = (x0 + x1) * 0.5, (y0 + y1) * 0.5
            yaw_v = math.atan2(y1 - y0, x1 - x0)
            add_box(bm_m, (mx, my, 8.2), (6.2, 1.45, 1.1), (0.0, 0.0, yaw_v))
            add_box(bm_g, (mx, my, 8.9), (6.4, 1.65, 0.24), (0.0, 0.0, yaw_v))
    bm_brz_g, bm_brz_a = bmesh.new(), bmesh.new()
    for bi in range(6):
        ba = math.radians(18 + bi * 28.8)
        bx, by = 24.4 * math.cos(ba), 24.4 * math.sin(ba)
        bz = 5.4 + (1.2 if bi % 2 == 0 else 0.0)
        add_cyl(bm_brz_g, (bx, by, bz - 0.4), (bx, by, bz + 0.5), 0.52, 0.92, 8)
        add_spike(bm_brz_a, (bx, by, bz + 0.5), (bx, by, bz + 2.0), 0.48, 5)
    for pi in range(8):
        pa = math.radians(-12 + pi * 29.0)
        if is_south_camera(pa):
            continue
        add_cyl(bm_s, (29.8 * math.cos(pa), 29.8 * math.sin(pa), -0.3), (29.8 * math.cos(pa), 29.8 * math.sin(pa), 1.4), 1.35, 1.1, 8)

    add_mesh_obj("ObsMarble", bm_m, m_marble)
    add_mesh_obj("ObsSlate", bm_s, m_slate)
    add_mesh_obj("ObsGold", bm_g, m_gold)
    add_mesh_obj("ObsAmberGlow", bm_a, m_amber)
    add_mesh_obj("AnimSpin_Armillary0", bm_arm0, m_gold, pivot=arm_c)
    add_mesh_obj("AnimSpin_Armillary1", bm_arm1, m_gold, pivot=arm_c)
    add_mesh_obj("AnimSpin_Armillary2", bm_arm2, m_amber, pivot=arm_c)
    add_mesh_obj("AnimPulse_ArmillaryCore", bm_core, m_amber, pivot=arm_c)
    add_mesh_obj("AnimBob_SkyIslandsRock", bm_isl_s, m_slate, pivot=(0, 32, 8))
    add_mesh_obj("AnimBob_SkyIslandsMarble", bm_isl_m, m_marble, pivot=(0, 32, 8))
    add_mesh_obj("AnimBob_SkyIslandsGold", bm_isl_g, m_gold, pivot=(0, 32, 8))
    add_mesh_obj("AnimBob_BraziersGold", bm_brz_g, m_gold, pivot=(0, 14, 6))
    add_mesh_obj("AnimBob_BraziersGlow", bm_brz_a, m_amber, pivot=(0, 14, 6))
    export_map(os.path.join(MAPS_DIR, "map_0.glb"))


# ==============================================================================
# MAP 1: ĐỀN ANH ĐÀO HUYẾT NGUYỆT (Blood-Moon Senbon Torii & Sakura Pagoda Shrine)
# ==============================================================================
def build_map_1_sakura_shrine():
    reset_scene()
    rng = random.Random(101)
    m_red = make_mat("sak_vermilion", (0.72, 0.08, 0.12, 1.0), metallic=0.16, roughness=0.34, tex_prefix="map_lacquer_wood")
    m_dark = make_mat("sak_obsidian", (0.16, 0.15, 0.20, 1.0), metallic=0.22, roughness=0.48, tex_prefix="map_shrine_stone")
    m_gold = make_mat("sak_gold", (0.94, 0.74, 0.28, 1.0), metallic=0.86, roughness=0.22, tex_prefix="map_gilded_bronze")
    m_bark = make_mat("sak_bark", (0.18, 0.11, 0.10, 1.0), metallic=0.04, roughness=0.82, tex_prefix="map_tree_bark")
    m_blos_a = make_foliage_card_mat("sak_blossom_foliage_pink", "foliage_sakura_card.png", (1.0, 0.68, 0.84, 1.0), (0.94, 0.30, 0.56, 1.0), emit_strength=0.14, roughness=0.58)
    m_blos_b = make_foliage_card_mat("sak_blossom_foliage_pale", "foliage_sakura_card.png", (1.0, 0.90, 0.94, 1.0), (1.0, 0.66, 0.80, 1.0), emit_strength=0.12, roughness=0.54)
    m_lamp = make_mat("sak_lamp_glow", (1.0, 0.64, 0.26, 1.0), metallic=0.04, roughness=0.18, emit_rgba=(1.0, 0.52, 0.18, 1.0), emit_strength=4.8)

    bm_red, bm_dark, bm_gold, bm_bark, bm_lamp = [bmesh.new() for _ in range(5)]
    sak_clusters_a, sak_clusters_b = [], []

    # 1. Monumental North Grand Myojin Torii + Iconic Senbon Torii Procession receding into the Blood Moon!
    add_torii_gate(bm_red, bm_dark, bm_gold, bm_lamp, (0.0, 26.8, 0.0), 13.4, 14.2, 0.0)
    for k in range(1, 5):
        y_t = 26.8 + k * 5.6
        add_torii_gate(bm_red, bm_dark, bm_gold, bm_lamp, (0.0, y_t, k * 0.45), 11.4 - k * 0.4, 12.2 - k * 0.35, 0.0)

    # 2. Twin 3-Tiered Japanese Crimson Pagodas flanking North-West & North-East!
    for sx in (-1, 1):
        px, py = sx * 24.0, 24.5
        yaw = -sx * 0.58
        add_box(bm_dark, (px, py, 1.1), (8.6, 8.6, 2.2), (0, 0, yaw))
        for tier in range(3):
            z0 = 2.2 + tier * 4.4
            w_t = 7.4 - tier * 1.4
            add_box(bm_red, (px, py, z0 + 1.4), (w_t * 0.72, w_t * 0.72, 2.8), (0, 0, yaw))
            add_box(bm_lamp, (px, py, z0 + 1.4), (w_t * 0.76, w_t * 0.32, 1.4), (0, 0, yaw))
            add_curved_pagoda_roof(bm_dark, bm_gold, (px, py, z0 + 2.85), w_t * 1.36, w_t * 1.36, 1.65, yaw)
        add_cyl(bm_gold, (px, py, 16.8), (px, py, 21.8), 0.28, 0.06, 8)

    # 3. Perimeter Stone Toro Lanterns & Sculpted Multi-Tiered Sakura Blossom Trees (Faceted clusters — NO smooth balls!)
    for i in range(16):
        ang = i * math.tau / 16.0
        if is_south_camera(ang) or abs(ang - math.pi * 0.5) < 0.30:
            continue
        r = 26.4
        x, y = r * math.cos(ang), r * math.sin(ang)
        if i % 2 == 0:
            # Carved Stone Toro Shrine Lantern with glowing amber fire-box
            add_box(bm_dark, (x, y, 0.35), (1.7, 1.7, 0.7), (0, 0, ang))
            add_cyl(bm_dark, (x, y, 0.7), (x, y, 3.0), 0.52, 0.38, 8)
            add_box(bm_dark, (x, y, 3.15), (1.55, 1.55, 0.32), (0, 0, ang))
            add_box(bm_lamp, (x, y, 3.72), (0.86, 0.86, 0.88), (0, 0, ang))
            add_curved_pagoda_roof(bm_dark, bm_gold, (x, y, 4.25), 2.25, 2.25, 0.92, ang)
        else:
            # Gnarled Ancient Sakura Tree leaning poetically toward the arena with crisp 2-tone blossom foliage clusters!
            rx, ry = (r + 3.0) * math.cos(ang), (r + 3.0) * math.sin(ang)
            in_x, in_y = -math.cos(ang), -math.sin(ang)
            p1 = Vector((rx + in_x * 0.8, ry + in_y * 0.8, 3.6))
            p2 = Vector((rx + in_x * 2.4, ry + in_y * 2.4, rng.uniform(7.2, 9.6)))
            add_cyl(bm_bark, (rx, ry, -0.5), p1, 0.92, 0.62, 8)
            add_cyl(bm_bark, p1, p2, 0.62, 0.32, 7)
            for b_k in range(5):
                ba = ang + math.pi + (b_k - 2.0) * 0.62
                blen = rng.uniform(3.2, 5.2)
                bt = p2 + Vector((math.cos(ba) * blen, math.sin(ba) * blen, rng.uniform(-0.3, 2.2)))
                add_cyl(bm_bark, p2, bt, 0.28, 0.10, 6)
                cl = (bt, rng.uniform(2.5, 3.6), rng.uniform(2.4, 3.4), rng.uniform(1.3, 1.9))
                (sak_clusters_a if b_k % 2 == 0 else sak_clusters_b).append(cl)

    # Low stone courtyard curb with vermilion rail posts
    for i in range(32):
        a = i * math.tau / 32.0
        x, y = 25.6 * math.cos(a), 25.6 * math.sin(a)
        add_box(bm_dark, (x, y, 0.32), (4.4, 1.1, 0.68), (0, 0, a + math.pi * 0.5))
        if i % 2 == 0:
            add_cyl(bm_red, (x, y, 0.6), (x, y, 1.45), 0.24, 0.22, 8)
            add_box(bm_gold, (x, y, 1.52), (0.34, 0.34, 0.18), (0, 0, a))

    add_mesh_obj("SakuraVermilion", bm_red, m_red)
    add_mesh_obj("SakuraStone", bm_dark, m_dark)
    add_mesh_obj("SakuraGold", bm_gold, m_gold)
    add_mesh_obj("SakuraTrunks", bm_bark, m_bark)
    add_foliage_card_mesh_obj("AnimSway_SakuraBlossomsPink", sak_clusters_a, m_blos_a, pivot=(0, 8, 8), cards_per_cluster=13, rng=rng)
    add_foliage_card_mesh_obj("AnimSway_SakuraBlossomsPale", sak_clusters_b, m_blos_b, pivot=(0, 8, 8), cards_per_cluster=13, rng=rng)
    add_mesh_obj("SakuraLanterns", bm_lamp, m_lamp)
    # Hanging Swaying Crimson-Gold Chochin Lanterns beneath Grand North Torii!
    for li, lx in enumerate((-4.2, -1.6, 1.6, 4.2)):
        bm_ch = bmesh.new()
        hy = 26.8
        hz = 11.4
        add_cyl(bm_ch, (lx, hy, hz), (lx, hy, hz - 1.4), 0.06, 0.06, 6)
        add_cyl(bm_ch, (lx, hy, hz - 1.4), (lx, hy, hz - 2.9), 0.56, 0.50, 10)
        add_mesh_obj(f"AnimPendulum_Chochin{li}", bm_ch, m_lamp, pivot=(lx, hy, hz))
    export_map(os.path.join(MAPS_DIR, "map_1.glb"))


# ==============================================================================
# MAP 2: THÁP GƯƠNG THIÊN THỂ (Ref #5 Astral Mirror Cathedral — Sapphire, Silver Marble & Gold)
# ==============================================================================
def build_map_2_astral_mirror():
    reset_scene()
    rng = random.Random(202)
    m_marble = make_mat("mir_white_marble", (0.52, 0.64, 0.84, 1.0), metallic=0.32, roughness=0.22, emit_strength=0.45, tex_prefix="map_astral_marble")
    m_indigo = make_mat("mir_indigo_stone", (0.12, 0.20, 0.38, 1.0), metallic=0.45, roughness=0.28, tex_prefix="map_obs_stone")
    m_gold = make_mat("mir_celestial_gold", (0.94, 0.78, 0.36, 1.0), metallic=0.90, roughness=0.18, tex_prefix="map_gilded_bronze")
    m_glass = make_mat("mir_crystal", (0.48, 0.90, 1.0, 1.0), metallic=0.78, roughness=0.06, emit_rgba=(0.28, 0.78, 1.0, 1.0), emit_strength=1.85)

    bm_m, bm_i, bm_g, bm_c = [bmesh.new() for _ in range(4)]

    # 1. Grand North Gothic-Astral Cathedral Portal + Giant Golden Crescent & Starlight Armillary!
    for sx in (-6.6, 6.6):
        add_fluted_column(bm_m, bm_g, sx, 26.6, 16.5, 1.32, False, rng)
        add_spike(bm_c, (sx, 26.6, 17.4), (sx, 26.6, 22.8), 0.92, 6)
        # Sculpted crystal seraph wing-blades flanking the portal!
        for w in range(4):
            ang_w = (0.32 + w * 0.24) * sx
            p0 = Vector((sx * 7.8, 27.2, 6.0 + w * 2.2))
            p1 = p0 + Vector((sx * (4.6 - w * 0.5), 0.5, 4.2 + w * 0.9))
            add_spike(bm_c if w % 2 == 0 else bm_m, p0, p1, 0.65 - w * 0.08, 4)
    # Pointed Gothic Arch Span connecting North Columns
    for k in range(14):
        u = k / 13.0
        for s_arch in (-1, 1):
            ax = s_arch * 6.6 * (1.0 - u)
            az = 16.5 + 6.4 * math.sin(u * math.pi * 0.5)
            add_box(bm_m, (ax, 26.6, az), (1.35, 1.85, 1.25), (0, -s_arch * (0.45 + 0.5 * u), 0))
            add_box(bm_g, (ax, 25.5, az), (1.35, 0.28, 0.35), (0, -s_arch * (0.45 + 0.5 * u), 0))
    # Giant Golden Celestial Halo Rings behind the Cathedral Portal (Counter-rotating!)
    bm_halo0, bm_halo1, bm_prisms, bm_prism_rings = bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new()
    add_ring(bm_halo0, (0.0, 31.0, 14.5), 12.2, 0.36, (0.0, 0.0, 0.0), 40, 8)
    add_ring(bm_halo1, (0.0, 32.5, 14.5), 14.8, 0.22, (0.24, 0.18, 0.0), 40, 6)

    # 2. 10 Tall Framed Mirror Monoliths & Levitating Crystal Prisms around East/West/North
    for i in range(12):
        ang = i * math.tau / 12.0
        if is_south_camera(ang) or abs(ang - math.pi * 0.5) < 0.30:
            continue
        r = 26.8
        x, y = r * math.cos(ang), r * math.sin(ang)
        h = 12.4 if i % 2 == 0 else 9.2
        add_box(bm_i, (x, y, 0.6), (3.4, 2.2, 1.2), (0, 0, ang + math.pi * 0.5))
        # Twin slender silver-gold frame pilasters holding a tall mirror-crystal panel!
        tx, ty = -math.sin(ang), math.cos(ang)
        for sd in (-1.2, 1.2):
            add_cyl(bm_m, (x + tx * sd, y + ty * sd, 1.1), (x + tx * sd, y + ty * sd, h), 0.38, 0.28, 8)
        add_box(bm_g, (x, y, h + 0.3), (3.2, 0.9, 0.65), (0, 0, ang + math.pi * 0.5))
        add_box(bm_c, (x, y, 1.2 + (h - 1.2) * 0.5), (2.0, 0.22, h - 1.6), (0, 0, ang + math.pi * 0.5))
        # Floating crystal octahedron crown above each mirror (animated levitation!)
        add_spike(bm_prisms, (x, y, h + 2.6), (x, y, h + 4.8), 0.85, 4)
        add_spike(bm_prisms, (x, y, h + 2.6), (x, y, h + 1.0), 0.85, 4)
        add_ring(bm_prism_rings, (x, y, h + 2.6), 1.45, 0.09, (0.4, 0.0, ang), 16, 6)

    # 3. Low gleaming marble & gold star-rim coping
    for i in range(32):
        a = i * math.tau / 32.0
        x, y = 25.6 * math.cos(a), 25.6 * math.sin(a)
        add_box(bm_i, (x, y, 0.28), (4.4, 1.05, 0.58), (0, 0, a + math.pi * 0.5))
        add_box(bm_g, (x, y, 0.62), (4.2, 0.24, 0.14), (0, 0, a + math.pi * 0.5))

    # Wave-15D: Gothic Rose Window (12 bronze-gold mullions), North marble steps & 8-point star plinths
    rose_c = (0.0, 26.8, 16.5)
    add_ring(bm_g, rose_c, 4.4, 0.22, (math.pi * 0.5, 0.0, 0.0), 32, 6)
    add_ring(bm_g, rose_c, 2.1, 0.14, (math.pi * 0.5, 0.0, 0.0), 24, 6)
    for rk in range(12):
        ra = rk * math.tau / 12.0
        add_cyl(bm_g, rose_c, (4.35 * math.cos(ra), 26.8, 16.5 + 4.35 * math.sin(ra)), 0.08, 0.06, 6)
    for st_k in range(4):
        add_box(bm_m, (0.0, 23.6 + st_k * 0.95, 0.18 + st_k * 0.22), (11.2 - st_k * 0.7, 1.05, 0.36))
    for i in range(12):
        ang = i * math.tau / 12.0
        if is_south_camera(ang) or abs(ang - math.pi * 0.5) < 0.30:
            continue
        r = 26.8
        x, y = r * math.cos(ang), r * math.sin(ang)
        add_box(bm_g, (x, y, 0.18), (4.2, 2.8, 0.22), (0, 0, ang + math.pi * 0.5))
        add_box(bm_g, (x, y, 0.22), (3.1, 3.1, 0.22), (0, 0, ang + math.pi * 0.75))
        tx, ty = -math.sin(ang), math.cos(ang)
        for sd in (-2.05, 2.05):
            add_cyl(bm_m, (x + tx * sd, y + ty * sd, 0.2), (x + tx * sd, y + ty * sd, 5.2), 0.22, 0.16, 8)
            add_spike(bm_g, (x + tx * sd, y + ty * sd, 5.2), (x + tx * sd, y + ty * sd, 6.4), 0.20, 6)

    add_mesh_obj("MirrorMarble", bm_m, m_marble)
    add_mesh_obj("MirrorIndigo", bm_i, m_indigo)
    add_mesh_obj("MirrorGold", bm_g, m_gold)
    add_mesh_obj("MirrorCrystals", bm_c, m_glass)
    add_mesh_obj("AnimSpin_Halo0", bm_halo0, m_gold, pivot=(0.0, 31.0, 14.5))
    add_mesh_obj("AnimSpin_Halo1", bm_halo1, m_glass, pivot=(0.0, 32.5, 14.5))
    add_mesh_obj("AnimBob_MirrorPrisms", bm_prisms, m_glass, pivot=(0.0, 8.0, 13.0))
    add_mesh_obj("AnimBob_MirrorPrismRings", bm_prism_rings, m_gold, pivot=(0.0, 8.0, 13.0))
    export_map(os.path.join(MAPS_DIR, "map_2.glb"))


# ==============================================================================
# MAP 3: HỐ ĐỊA NGỤC HẮC DIỆN THẠCH (Ref #1 DMC5 Fractured Wet-Obsidian Caldera & Crimson-Violet Crystals)
# ==============================================================================
def build_map_3_volcanic_crater():
    reset_scene()
    rng = random.Random(303)
    m_obsidian = make_mat("crater_obsidian", (0.10, 0.11, 0.16, 1.0), metallic=0.38, roughness=0.18, emit_strength=0.95, tex_prefix="map_volcanic_rock")
    m_basalt = make_mat("crater_basalt", (0.19, 0.16, 0.21, 1.0), metallic=0.14, roughness=0.68, emit_strength=0.55, tex_prefix="map_volcanic_rock")
    m_magma = make_mat("crater_magenta_core", (1.0, 0.30, 0.62, 1.0), metallic=0.06, roughness=0.12, emit_rgba=(1.0, 0.22, 0.56, 1.0), emit_strength=2.35)
    m_ember = make_mat("crater_ember_lava", (1.0, 0.44, 0.14, 1.0), metallic=0.05, roughness=0.16, emit_rgba=(1.0, 0.36, 0.08, 1.0), emit_strength=2.15)

    bm_obs, bm_bas, bm_mag, bm_emb = [bmesh.new() for _ in range(4)]

    # 1. Fractured Glossy Wet-Obsidian Tectonic Ring Slabs tilting outward with blazing magma fissures!
    for i in range(30):
        ang = i * math.tau / 30.0
        r = 26.6 + rng.uniform(-0.4, 1.1)
        cx, cy = r * math.cos(ang), r * math.sin(ang)
        is_s = is_south_camera(ang)
        slab_len = rng.uniform(2.8, 4.6) if is_s else rng.uniform(6.2, 12.2)
        slab_w = rng.uniform(3.2, 4.8)
        slab_t = rng.uniform(1.1, 2.0)
        tilt_out = rng.uniform(0.24, 0.42) if is_s else rng.uniform(0.46, 0.84)
        rot = Euler((0, 0, ang + math.pi * 0.5)).to_matrix() @ Euler((tilt_out, rng.uniform(-0.18, 0.18), 0)).to_matrix()
        mat = Matrix.Translation((cx, cy, slab_len * 0.24 - 0.5)) @ rot.to_4x4() @ Matrix.Diagonal((slab_w, slab_t, slab_len, 1.0))
        bmesh.ops.create_cube(bm_obs, size=1.0, matrix=mat)
        # Blazing under-slab magma seam
        add_box(bm_mag if i % 2 == 0 else bm_emb, (cx * 0.96, cy * 0.96, 0.24), (3.8, 0.48, 0.34), (0, 0, ang + math.pi * 0.5))
        if not is_s and i % 6 == 2:
            add_fallen_sword_prop(bm_obs, bm_emb, cx * 1.02, cy * 1.02, 1.35, ang)

    # 2. North Colossal Shattered Qliphoth Crystal Maw & Obsidian Rib Arch!
    for sx in (-1, 1):
        for rib in range(4):
            rx = sx * (7.2 + rib * 1.8)
            ry = 28.0 + rib * 2.2
            p0 = Vector((rx, ry, -0.5))
            p1 = Vector((rx * 0.72, ry, 9.5 + rib * 2.1))
            p2 = Vector((sx * (2.6 + rib * 0.6), ry, 15.8 + rib * 1.8))
            add_cyl(bm_obs, p0, p1, 1.55, 1.10, 6)
            add_cyl(bm_obs, p1, p2, 1.10, 0.35, 6)
        add_rock_crag(bm_mag, (sx * 5.8, 27.6, 0.0), 1.65, 12.8, (0, -sx * 0.22, 0), rng, 5)

    # 3. Outer Volcanic Basalt Cliffs + Glowing Magenta/Ember Crystal Clusters & Lava Veins
    for i in range(18):
        ang = math.radians(-150 + i * (300.0 / 17.0))
        if is_south_camera(ang):
            continue
        r = 37.5 + rng.uniform(2.0, 12.0)
        cx, cy = r * math.cos(ang), r * math.sin(ang)
        h = rng.uniform(16.0, 34.0)
        add_rock_crag(bm_bas, (cx, cy, -3.0), rng.uniform(5.2, 9.2), h, (rng.uniform(-0.14, 0.14), rng.uniform(-0.14, 0.14), ang), rng, 7)
        if i % 2 == 0:
            # Glowing vertical lava cascade cutting down cliff face!
            add_box(bm_emb, (cx - math.cos(ang) * 3.8, cy - math.sin(ang) * 3.8, h * 0.38), (0.85, 0.65, h * 0.72), (0, 0, ang))
    for i in range(12):
        ang = math.radians(-18 + i * 20.0)
        r = 29.2 + rng.uniform(0.4, 4.2)
        cx, cy = r * math.cos(ang), r * math.sin(ang)
        for s in range(3):
            sh = rng.uniform(5.0, 12.0)
            sr = rng.uniform(0.65, 1.35)
            ox, oy = cx + rng.uniform(-2.0, 2.0), cy + rng.uniform(-2.0, 2.0)
            add_rock_crag(bm_mag if s % 2 == 0 else bm_emb, (ox, oy, -0.4), sr, sh, (rng.uniform(-0.32, 0.32), rng.uniform(-0.32, 0.32), rng.uniform(0, 3)), rng, 5)

    # 4. Levitating Obsidian Monolith Shards hovering dramatically in mid-air (Ref #1 — Orbiting & Rising!)
    bm_sh0, bm_sh1 = bmesh.new(), bmesh.new()
    for k in range(18):
        ang = rng.uniform(-0.35, math.pi + 0.35)
        r = 27.5 + rng.uniform(0.5, 11.0)
        z = rng.uniform(5.0, 18.5)
        target_bm = bm_sh0 if k % 2 == 0 else bm_sh1
        add_rock_crag(target_bm, (r * math.cos(ang), r * math.sin(ang), z), rng.uniform(0.75, 1.75), rng.uniform(1.8, 4.2), (rng.uniform(-0.6, 0.6), rng.uniform(-0.6, 0.6), rng.uniform(0, 3)), rng, 5)

    # Wave-15D: Hexagonal stepped basalt pillar clusters along East/West ridges & 4 swaying obsidian chains on North Maw
    for side_b in (-1, 1):
        for cl in range(3):
            ca = math.radians(16 + cl * 18) if side_b > 0 else math.radians(164 - cl * 18)
            cx, cy = 31.8 * math.cos(ca), 31.8 * math.sin(ca)
            for hp in range(5):
                ox, oy = cx + rng.uniform(-2.6, 2.6), cy + rng.uniform(-2.6, 2.6)
                ph = 3.2 + hp * 2.1 + rng.uniform(-0.6, 1.2)
                add_cyl(bm_bas, (ox, oy, -0.5), (ox, oy, ph), 1.05, 0.96, 6)
                add_box(bm_emb, (ox, oy, 0.28), (1.35, 1.35, 0.14), (0, 0, hp * 0.6))
    bm_chains = bmesh.new()
    for ch_x in (-5.2, -2.8, 2.8, 5.2):
        top_z = 16.0 - abs(ch_x) * 0.32
        for lk in range(6):
            lz = top_z - lk * 1.15
            add_ring(bm_chains, (ch_x, 28.8, lz), 0.42, 0.11, (math.pi * 0.5, 0.0, (math.pi * 0.5 if lk % 2 else 0.0)), 12, 6)

    add_mesh_obj("CraterObsidian", bm_obs, m_obsidian)
    add_mesh_obj("CraterBasaltCliffs", bm_bas, m_basalt)
    add_mesh_obj("CraterMagentaCrystals", bm_mag, m_magma)
    add_mesh_obj("CraterLavaSeams", bm_emb, m_ember)
    add_mesh_obj("AnimOrbit_LavaShards0", bm_sh0, m_obsidian, pivot=(0.0, 0.0, 11.0))
    add_mesh_obj("AnimOrbit_LavaShards1", bm_sh1, m_obsidian, pivot=(0.0, 0.0, 12.5))
    add_mesh_obj("AnimSway_Chains", bm_chains, m_obsidian, pivot=(0.0, 28.8, 15.2))
    export_map(os.path.join(MAPS_DIR, "map_3.glb"))


# ==============================================================================
# MAP 4: THÁNH ĐỊA ĐÌNH PHONG ĐỎ BAN NGÀY (Reference Video — Curved-Eave Pavilion & Autumn Maples!)
# ==============================================================================
def build_map_4_maple_courtyard():
    reset_scene()
    rng = random.Random(404)
    m_stone = make_mat("map4_warm_stone", (0.52, 0.49, 0.46, 1.0), metallic=0.06, roughness=0.62, tex_prefix="map_shrine_stone")
    m_wood = make_mat("map4_crimson_wood", (0.48, 0.11, 0.08, 1.0), metallic=0.10, roughness=0.44, tex_prefix="map_lacquer_wood")
    m_roof = make_mat("map4_azure_tile", (0.14, 0.19, 0.29, 1.0), metallic=0.32, roughness=0.36, tex_prefix="map_pagoda_roof")
    m_gold = make_mat("map4_gold", (0.94, 0.72, 0.24, 1.0), metallic=0.86, roughness=0.22, tex_prefix="map_gilded_bronze")
    m_shoji = make_mat("map4_shoji_warm", (1.0, 0.84, 0.52, 1.0), metallic=0.02, roughness=0.42, emit_rgba=(1.0, 0.74, 0.34, 1.0), emit_strength=1.45)
    m_maple_r = make_foliage_card_mat("map4_maple_foliage_scarlet", "foliage_maple_card.png", (1.0, 0.34, 0.24, 1.0), (0.76, 0.14, 0.08, 1.0), emit_strength=0.12, roughness=0.60)
    m_maple_o = make_foliage_card_mat("map4_maple_foliage_amber", "foliage_maple_card.png", (1.0, 0.68, 0.30, 1.0), (0.82, 0.36, 0.08, 1.0), emit_strength=0.10, roughness=0.58)
    m_maple_g = make_foliage_card_mat("map4_maple_foliage_gold", "foliage_maple_card.png", (1.0, 0.90, 0.42, 1.0), (0.72, 0.52, 0.12, 1.0), emit_strength=0.08, roughness=0.56)

    bm_st, bm_wd, bm_rf, bm_gd, bm_sh = [bmesh.new() for _ in range(5)]
    maple_clusters = [[], [], []]

    # 1. Grand North 2-Tiered Eastern Palace Pavilion with Curved Swept Eaves, Steps & Warm Shoji Screens!
    add_box(bm_st, (0, 29.0, 0.9), (20.5, 8.2, 2.2))
    # Stepped grand stone stairway approaching the pavilion
    for step in range(4):
        add_box(bm_st, (0, 24.4 + step * 0.6, 0.24 + step * 0.42), (7.6, 1.2, 0.46))
    # Main Hall Columns & Warm Shoji Lattice Wall
    for sx in (-8.2, -4.6, -1.8, 1.8, 4.6, 8.2):
        add_cyl(bm_wd, (sx, 26.2, 1.9), (sx, 26.2, 9.4), 0.52, 0.44, 10)
        add_cyl(bm_gd, (sx, 26.2, 1.9), (sx, 26.2, 2.5), 0.62, 0.56, 10)
    add_box(bm_wd, (0, 29.4, 5.6), (15.8, 4.2, 7.2))
    add_box(bm_sh, (0, 27.2, 5.8), (12.8, 0.25, 4.6))
    # Wooden lattice mullions across the Shoji screen
    for mx in (-4.2, -2.1, 0.0, 2.1, 4.2):
        add_box(bm_wd, (mx, 27.05, 5.8), (0.22, 0.24, 4.8))
    add_box(bm_wd, (0, 27.05, 5.8), (13.0, 0.24, 0.22))
    # Tier 1 & Tier 2 Authentic Sweeping Curved Pagoda Roofs (solidly seated beams, columns & mullions — zero gap!)
    add_curved_pagoda_roof(bm_rf, bm_gd, (0, 28.8, 9.6), 23.2, 11.4, 2.8, 0.0)
    add_box(bm_wd, (0, 29.0, 13.6), (11.2, 5.2, 3.4))
    add_box(bm_sh, (0, 26.3, 13.5), (7.8, 0.22, 2.2))
    for sx2 in (-5.2, 5.2):
        add_cyl(bm_wd, (sx2, 26.25, 11.8), (sx2, 26.25, 15.1), 0.36, 0.32, 8)
    for mx2 in (-2.0, 0.0, 2.0):
        add_box(bm_wd, (mx2, 26.18, 13.5), (0.20, 0.24, 2.4))
    add_box(bm_wd, (0, 26.25, 14.88), (11.6, 0.50, 0.56))
    add_curved_pagoda_roof(bm_rf, bm_gd, (0, 29.0, 15.05), 16.4, 8.6, 2.4, 0.0)

    # 2. Twin Flanking Moon-Viewing Pavilions on East & West!
    for sx in (-1, 1):
        px, py = sx * 29.5, 11.5
        yaw = -sx * 1.15
        add_box(bm_st, (px, py, 0.7), (9.0, 9.0, 1.6), (0, 0, yaw))
        for cx_l in (-3.0, 3.0):
            for cy_l in (-3.0, 3.0):
                p = Vector((px, py, 1.4)) + Euler((0, 0, yaw)).to_matrix() @ Vector((cx_l, cy_l, 0))
                add_cyl(bm_wd, p, p + Vector((0, 0, 5.8)), 0.36, 0.32, 8)
        add_box(bm_sh, (px, py, 4.6), (3.8, 3.8, 3.6), (0, 0, yaw))
        add_box(bm_wd, (px, py, 6.65), (6.2, 6.2, 1.25), (0, 0, yaw))
        add_curved_pagoda_roof(bm_rf, bm_gd, (px, py, 7.0), 11.8, 11.8, 2.2, yaw)

    # 3. White Carved Stone Balustrades, Warm Lantern Posts & Multi-Color Autumn Maple Trees (3 Leaf Shades!)
    for i in range(18):
        ang = i * math.tau / 18.0
        if abs(ang - math.pi * 0.5) < 0.34:
            continue
        x, y = 25.8 * math.cos(ang), 25.8 * math.sin(ang)
        add_box(bm_st, (x, y, 0.55), (5.0, 0.58, 1.1), (0, 0, ang + math.pi * 0.5))
        add_cyl(bm_st, (x, y, 0.0), (x, y, 1.68), 0.38, 0.34, 8)
        if i % 3 == 0 and not is_south_camera(ang):
            # Courtyard Hanging Lantern Pillar
            add_cyl(bm_wd, (x, y, 1.65), (x, y, 4.4), 0.24, 0.18, 8)
            add_box(bm_sh, (x, y, 4.8), (0.85, 0.85, 0.95), (0, 0, ang))
            add_curved_pagoda_roof(bm_rf, bm_gd, (x, y, 5.38), 1.95, 1.95, 0.72, ang)
        if not is_south_camera(ang) and i % 2 == 1:
            tx, ty = 29.8 * math.cos(ang), 29.8 * math.sin(ang)
            in_x, in_y = -math.cos(ang), -math.sin(ang)
            mid = Vector((tx + in_x * 0.7, ty + in_y * 0.7, 3.8))
            top = Vector((tx + in_x * 1.8, ty + in_y * 1.8, rng.uniform(7.6, 10.6)))
            add_cyl(bm_wd, (tx, ty, -0.5), mid, 0.88, 0.58, 8)
            add_cyl(bm_wd, mid, top, 0.58, 0.30, 7)
            for k in range(5):
                ba = ang + math.pi + (k - 2.0) * 0.65
                br = top + Vector((math.cos(ba) * rng.uniform(3.0, 4.8), math.sin(ba) * rng.uniform(3.0, 4.8), rng.uniform(-0.2, 2.0)))
                add_cyl(bm_wd, top, br, 0.24, 0.09, 6)
                maple_clusters[(i + k) % 3].append((br, rng.uniform(2.5, 3.6), rng.uniform(2.3, 3.4), rng.uniform(1.2, 1.8)))

    add_mesh_obj("CourtyardStone", bm_st, m_stone)
    add_mesh_obj("CourtyardTimber", bm_wd, m_wood)
    add_mesh_obj("CourtyardRoofs", bm_rf, m_roof)
    add_mesh_obj("CourtyardGold", bm_gd, m_gold)
    add_mesh_obj("CourtyardShoji", bm_sh, m_shoji)
    add_foliage_card_mesh_obj("AnimSway_MapleScarlet", maple_clusters[0], m_maple_r, pivot=(0, 6, 8), cards_per_cluster=13, rng=rng)
    add_foliage_card_mesh_obj("AnimSway_MapleAmber", maple_clusters[1], m_maple_o, pivot=(0, 6, 8), cards_per_cluster=13, rng=rng)
    add_foliage_card_mesh_obj("AnimSway_MapleGold", maple_clusters[2], m_maple_g, pivot=(0, 6, 8), cards_per_cluster=13, rng=rng)
    # Hanging Warm Palace Lanterns swaying gently under North Pavilion eaves!
    for li, lx in enumerate((-5.8, 5.8)):
        bm_pl4 = bmesh.new()
        add_cyl(bm_pl4, (lx, 25.0, 9.2), (lx, 25.0, 8.1), 0.06, 0.06, 6)
        add_cyl(bm_pl4, (lx, 25.0, 8.1), (lx, 25.0, 6.6), 0.54, 0.48, 10)
        add_mesh_obj(f"AnimPendulum_Pavilion{li}", bm_pl4, m_shoji, pivot=(lx, 25.0, 9.2))
    export_map(os.path.join(MAPS_DIR, "map_4.glb"))


# ==============================================================================
# MAP 5: TÀN TÍCH HÀNH TINH XANH NỨT ĐÔI (Ref #4 Bleak Faith Megalith Columns + Colossal 3D Split Planet!)
# ==============================================================================
def build_map_5_split_planet():
    reset_scene()
    rng = random.Random(505)
    m_ruin = make_mat("ref4_megalith_stone", (0.24, 0.30, 0.38, 1.0), metallic=0.14, roughness=0.72, emit_strength=0.65, tex_prefix="map_planet_ruin")
    m_dark = make_mat("ref4_basalt_slab", (0.12, 0.16, 0.22, 1.0), metallic=0.18, roughness=0.66, tex_prefix="map_obs_stone")
    m_teal = make_mat("ref4_teal_rift", (0.22, 0.94, 1.0, 1.0), metallic=0.10, roughness=0.14, emit_rgba=(0.18, 0.92, 1.0, 1.0), emit_strength=2.35)
    m_planet = make_mat("ref4_planet_crust", (0.14, 0.46, 0.62, 1.0), metallic=0.06, roughness=0.66, emit_strength=0.95, tex_prefix="map_planet_ruin")

    bm_r, bm_d, bm_t, bm_pl = [bmesh.new() for _ in range(4)]

    # 1. Monumental Bleak Faith Fluted Megalith Columns framing the Colossal Split Planet (Ref #4 exact silhouette!)
    for sx in (-7.2, 7.2):
        add_fluted_column(bm_r, bm_d, sx, 26.8, 18.0, 1.65, False, rng)
        # Glowing turquoise rift obelisk braziers flanking the stairs
        add_box(bm_d, (sx * 0.62, 25.0, 0.8), (1.8, 1.8, 1.6))
        add_spike(bm_t, (sx * 0.62, 25.0, 1.6), (sx * 0.62, 25.0, 4.6), 0.55, 5)
    # Grand Broken North Megalith Steps leading out toward the chasm
    for st_i in range(4):
        add_box(bm_d, (0, 24.5 + st_i * 1.1, 0.22 + st_i * 0.25), (10.5 - st_i * 0.4, 1.3, 0.48))
    # Jagged Broken Arch Lintels tilting dramatically inward
    add_box(bm_r, (-4.2, 26.8, 18.8), (7.6, 2.4, 1.8), (0, 0.16, 0))
    add_box(bm_r, (4.8, 26.8, 18.4), (6.4, 2.4, 1.7), (0, -0.20, 0))

    # 2. 12 Towering Weathered Fluted Ruin Columns & Fallen Stone Drums encircling the Arena
    for i in range(14):
        ang = i * math.tau / 14.0
        if abs(ang - math.pi * 0.5) < 0.34:
            continue
        r = 27.6 + (1.8 if i % 2 == 1 else 0.0)
        x, y = r * math.cos(ang), r * math.sin(ang)
        if is_south_camera(ang):
            add_fluted_column(bm_r, bm_d, x, y, rng.uniform(1.6, 2.8), 1.05, True, rng)
        else:
            broken = (i % 3 != 0)
            h = rng.uniform(9.5, 16.5) if broken else rng.uniform(16.5, 21.0)
            add_fluted_column(bm_r, bm_d, x, y, h, rng.uniform(1.15, 1.48), broken, rng)
            if i % 2 == 0:
                add_spike(bm_t, (x - math.cos(ang) * 1.8, y - math.sin(ang) * 1.8, 0.0), (x - math.cos(ang) * 1.8, y - math.sin(ang) * 1.8, rng.uniform(2.8, 5.2)), 0.42, 5)

    # 3. Cracked Stone Rim Slabs all around perimeter
    for i in range(32):
        a = i * math.tau / 32.0
        x, y = 25.8 * math.cos(a), 25.8 * math.sin(a)
        add_box(bm_d, (x, y, 0.32), (4.6, 1.8, 0.72), (rng.uniform(-0.04, 0.04), rng.uniform(-0.04, 0.04), a + math.pi * 0.5))
        if not is_south_camera(a) and i in (4, 12, 20, 28):
            add_fallen_sword_prop(bm_r, bm_t, x * 1.06, y * 1.06, 1.45, a)

    # 4. COLOSSAL 3D SHATTERED BLUE PLANET TOWERING ABOVE THE NORTH PORTAL & MIRROR GATES (Ref #4 Iconic Centerpiece!)
    p_center = Vector((1.5, 74.0, 25.5))
    p_rad = 38.0
    for side in (-1, 1):
        bm_half = bmesh.new()
        bmesh.ops.create_icosphere(bm_half, subdivisions=3, radius=p_rad)
        del_verts = []
        for v in bm_half.verts:
            proj = v.co.x * 0.88 - v.co.z * 0.47
            if (side < 0 and proj > -3.2) or (side > 0 and proj < 4.4):
                del_verts.append(v)
            else:
                crater = math.sin(v.co.x * 0.19) * math.cos(v.co.z * 0.22) * 1.45
                v.co += v.co.normalized() * crater + p_center + Vector((side * 3.0, 0.0, side * -1.4))
        bmesh.ops.delete(bm_half, geom=del_verts, context="VERTS")
        m_tmp = bpy.data.meshes.new("tmp_p5")
        bm_half.to_mesh(m_tmp)
        bm_half.free()
        bm_pl.from_mesh(m_tmp)
        bpy.data.meshes.remove(m_tmp)
    # Floating dark continental shards suspended inside the glowing planet rift (Slowly drifting!)
    bm_pshard, bm_pcore = bmesh.new(), bmesh.new()
    for f_i in range(16):
        t = (f_i / 15.0) - 0.5
        fx = p_center.x + t * 16.0 + rng.uniform(-3.4, 3.4)
        fy = p_center.y - rng.uniform(5.0, 17.0)
        fz = p_center.z + t * 34.0 + rng.uniform(-2.8, 2.8)
        add_rock_crag(bm_pshard, (fx, fy, fz), rng.uniform(1.8, 4.2), rng.uniform(2.6, 5.8), (rng.uniform(-0.7, 0.7), rng.uniform(-0.7, 0.7), rng.uniform(0, 3)), rng, 6)
    # Blazing Turquoise Planetary Core Orb & Rift Energy Pillar inside the split (Pulsing!)
    bmesh.ops.create_icosphere(bm_pcore, subdivisions=2, radius=8.2, matrix=Matrix.Translation((0.5, 68.0, 21.5)))
    bmesh.ops.create_icosphere(bm_pcore, subdivisions=2, radius=14.0, matrix=Matrix.Translation((1.2, 76.0, 25.5)) @ Matrix.Diagonal((0.32, 0.32, 2.3, 1.0)) @ Euler((0, -0.44, 0)).to_matrix().to_4x4())

    add_mesh_obj("SplitPlanetMegaliths", bm_r, m_ruin)
    add_mesh_obj("SplitPlanetBasalt", bm_d, m_dark)
    add_mesh_obj("SplitPlanetRiftSpikes", bm_t, m_teal, smooth=True)
    add_mesh_obj("SplitPlanetCrust", bm_pl, m_planet)
    add_mesh_obj("AnimDrift_PlanetShards", bm_pshard, m_dark, pivot=(1.5, 65.0, 25.5))
    add_mesh_obj("AnimPulse_PlanetCore", bm_pcore, m_teal, smooth=True, pivot=(1.0, 72.0, 24.0))
    # Wave-15D: Broken megalith cross-lintels, fallen rune column drums & orbiting mid-ground ruin shard ring
    bm_extra_r, bm_extra_t, bm_orb_r = bmesh.new(), bmesh.new(), bmesh.new()
    for side_m in (-1, 1):
        add_box(bm_extra_r, (side_m * 14.5, 23.2, 12.6), (9.8, 1.8, 1.35), (0.0, side_m * 0.14, -side_m * 0.34))
        add_box(bm_extra_r, (side_m * 22.8, 13.8, 10.4), (7.6, 1.6, 1.25), (0.0, -side_m * 0.18, side_m * 0.88))
        for dk in range(3):
            dx, dy = side_m * (24.5 + dk * 2.2), 2.0 + dk * 4.5
            add_cyl(bm_extra_r, (dx, dy, 0.9), (dx + side_m * 1.4, dy + 1.8, 0.85), 1.05, 0.98, 10)
            add_ring(bm_extra_t, (dx + side_m * 0.7, dy + 0.9, 0.92), 1.06, 0.08, (math.pi * 0.38, 0.0, 0.65), 16, 6)
    for rk in range(12):
        ra = math.radians(-12 + rk * 18.5)
        rr = 34.5 + rng.uniform(-2.0, 3.5)
        rz = 10.0 + rng.uniform(-2.5, 7.5)
        add_rock_crag(bm_orb_r, (rr * math.cos(ra), rr * math.sin(ra), rz), rng.uniform(0.9, 1.6), rng.uniform(2.0, 3.8), (rng.uniform(-0.5, 0.5), rng.uniform(-0.5, 0.5), ra), rng, 5)
    add_mesh_obj("SplitPlanetExtraLintels", bm_extra_r, m_ruin)
    add_mesh_obj("SplitPlanetExtraRunes", bm_extra_t, m_teal)
    add_mesh_obj("AnimOrbit_RuinShards", bm_orb_r, m_ruin, pivot=(0.0, 8.0, 12.0))
    export_map(os.path.join(MAPS_DIR, "map_5.glb"))


# ==============================================================================
# MAP 6: ĐỈNH TUYẾT LÔI VƯƠNG (Ref #6 Black Myth: Wukong Ink-Wash Snowy Peaks, Pine Crags & Thunder Shrine!)
# ==============================================================================
def build_map_6_snow_lightning():
    reset_scene()
    rng = random.Random(606)
    m_rock = make_mat("snow_cliff_ink", (0.14, 0.17, 0.24, 1.0), metallic=0.10, roughness=0.78, tex_prefix="map_snow_rock")
    m_snow = make_mat("snow_drift_white", (0.88, 0.93, 0.99, 1.0), metallic=0.02, roughness=0.56, tex_prefix="map_snow_rock")
    m_bark = make_mat("snow_pine_bark", (0.09, 0.08, 0.11, 1.0), metallic=0.04, roughness=0.88, tex_prefix="map_tree_bark")
    m_pine = make_foliage_card_mat("snow_pine_foliage_cards", "foliage_pine_card.png", (0.94, 1.0, 1.0, 1.0), (0.35, 0.52, 0.64, 1.0), emit_strength=0.06, roughness=0.68)
    m_bronze = make_mat("snow_ancient_bronze", (0.58, 0.44, 0.24, 1.0), metallic=0.78, roughness=0.38, tex_prefix="map_gilded_bronze")
    m_ice_glow = make_mat("snow_thunder_crystal", (0.48, 0.88, 1.0, 1.0), metallic=0.12, roughness=0.12, emit_rgba=(0.42, 0.86, 1.0, 1.0), emit_strength=3.2)

    bm_rk, bm_sn, bm_bk, bm_br, bm_ic = [bmesh.new() for _ in range(5)]
    pine_clusters = []

    # 1. North Ruined Snow-Covered Mountain Shrine Gate + Suspended Ancient Bronze Thunder Bell!
    for sx in (-6.4, 6.4):
        add_rock_crag(bm_rk, (sx, 27.6, -0.5), 2.5, 14.5, (0, -sx * 0.12, 0), rng, 6)
        add_rock_crag(bm_sn, (sx, 27.2, 8.8), 2.1, 6.2, (0, -sx * 0.12, 0), rng, 6)
        add_spike(bm_ic, (sx * 0.72, 26.2, 0.5), (sx * 0.72, 26.2, 9.2), 0.92, 5)
    # Ancient weathered timber & snow-laden shrine beam spanning North crags
    add_box(bm_bk, (0, 27.6, 12.6), (15.6, 1.4, 1.2))
    add_box(bm_sn, (0, 27.6, 13.4), (15.2, 1.5, 0.65))
    # Giant suspended bronze temple bell under the snow beam (Pivoted at top beam hinge to toll in storm!)
    bm_bell, bm_bell_halo = bmesh.new(), bmesh.new()
    add_cyl(bm_bell, (0, 27.6, 9.2), (0, 27.6, 12.2), 1.65, 1.05, 12)
    add_ring(bm_bell_halo, (0, 27.6, 10.2), 2.35, 0.14, (0.2, 0.0, 0.0), 20, 6)

    # 2. Rugged Ink-Wash Snow-Capped Cliff Perimeter & Thunder Conductor Crystals!
    for i in range(22):
        ang = i * math.tau / 22.0
        if abs(ang - math.pi * 0.5) < 0.30:
            continue
        r = 27.2 + rng.uniform(-0.4, 2.0)
        cx, cy = r * math.cos(ang), r * math.sin(ang)
        is_s = is_south_camera(ang)
        h = rng.uniform(1.0, 2.2) if is_s else rng.uniform(3.4, 7.6)
        rad = rng.uniform(2.4, 4.2)
        add_rock_crag(bm_rk, (cx, cy, -0.5), rad, h, (rng.uniform(-0.15, 0.15), rng.uniform(-0.15, 0.15), ang), rng, 6)
        add_rock_crag(bm_sn, (cx, cy, h * 0.54), rad * 0.90, h * 0.52, (0, 0, ang), rng, 6)
        if not is_s and i % 3 == 0:
            add_spike(bm_ic, (cx - math.cos(ang) * 1.4, cy - math.sin(ang) * 1.4, 0.0), (cx - math.cos(ang) * 1.4, cy - math.sin(ang) * 1.4, rng.uniform(5.2, 9.8)), 0.78, 5)

    # 3. Sculpted Alpine Snow-Laden Ancient Pines & Gnarled Black Wukong Winter Trees!
    for ang_deg in [14, 38, 62, 118, 142, 166, 192, -12]:
        ang = math.radians(ang_deg)
        r = 30.2 + rng.uniform(0.0, 3.0)
        bx, by = r * math.cos(ang), r * math.sin(ang)
        h_t = rng.uniform(8.5, 12.5)
        add_cyl(bm_bk, (bx, by, -0.4), (bx, by, h_t), 0.55, 0.18, 7)
        # 3 layered alpine snow-dusted pine frond card tiers (zero bare low-poly cones!)
        for tier in range(3):
            tz = h_t * (0.36 + tier * 0.25)
            trad = (3.4 - tier * 0.72)
            pine_clusters.append((Vector((bx, by, tz + 1.1)), trad, trad, 1.25))

    # 4. Towering Ink-Wash Himalayan Jagged Mountain Peaks encircling North/East/West Horizon!
    for i in range(18):
        ang = math.radians(-18 + i * (216.0 / 17.0))
        r = 44.0 + rng.uniform(3.0, 20.0)
        cx, cy = r * math.cos(ang), r * math.sin(ang)
        h = rng.uniform(26.0, 52.0)
        rad = rng.uniform(9.0, 16.5)
        add_rock_crag(bm_rk, (cx, cy, -4.0), rad, h, (rng.uniform(-0.10, 0.10), rng.uniform(-0.10, 0.10), ang), rng, 7)
        add_rock_crag(bm_sn, (cx, cy, h * 0.44), rad * 0.74, h * 0.60, (0, 0, ang), rng, 6)

    add_mesh_obj("SummitInkCliffs", bm_rk, m_rock)
    add_mesh_obj("SummitSnowBlanket", bm_sn, m_snow)
    add_mesh_obj("SummitPineTrunks", bm_bk, m_bark)
    add_foliage_card_mesh_obj("AnimSway_SummitPineBoughs", pine_clusters, m_pine, pivot=(0, 8, 6), cards_per_cluster=14, rng=rng, droop=0.22)
    add_mesh_obj("AnimBell_ThunderBell", bm_bell, m_bronze, pivot=(0.0, 27.6, 12.4))
    add_mesh_obj("AnimBell_ThunderBellHalo", bm_bell_halo, m_ice_glow, pivot=(0.0, 27.6, 12.4))
    add_mesh_obj("SummitThunderCrystals", bm_ic, m_ice_glow)
    export_map(os.path.join(MAPS_DIR, "map_6.glb"))


if __name__ == "__main__":
    import sys
    only_ids = None
    if "--" in sys.argv:
        extra = sys.argv[sys.argv.index("--") + 1:]
        if "--only" in extra:
            oi = extra.index("--only")
            if oi + 1 < len(extra):
                only_ids = {int(x.strip()) for x in extra[oi + 1].split(",") if x.strip().isdigit()}
    builders = {
        0: build_map_0_eclipse_observatory,
        1: build_map_1_sakura_shrine,
        2: build_map_2_astral_mirror,
        3: build_map_3_volcanic_crater,
        4: build_map_4_maple_courtyard,
        5: build_map_5_split_planet,
        6: build_map_6_snow_lightning,
    }
    for mid, fn in builders.items():
        if only_ids is None or mid in only_ids:
            fn()
    print("ALL_SELECTED_MASTER_MAPS_EXPORTED_OK", sorted(only_ids) if only_ids else "ALL")
