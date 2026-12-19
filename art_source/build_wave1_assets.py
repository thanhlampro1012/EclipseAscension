import bpy
import bmesh
import math
import os
import random
from mathutils import Euler, Matrix, Vector

ROOT = r"d:\GITHUB\EclipseAscension\custom_assets"
UAL_GLB = os.path.join(ROOT, "animations", "quaternius_ual1_cc0.glb")
WEAPONS_DIR = os.path.join(ROOT, "weapons")
MAPS_DIR = os.path.join(ROOT, "maps")
BOSSES_DIR = os.path.join(ROOT, "bosses")


def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for d in [WEAPONS_DIR, MAPS_DIR, BOSSES_DIR]:
        os.makedirs(d, exist_ok=True)


def make_mat(name, base_rgba, metallic=0.1, roughness=0.5, emit_rgba=None, emit_strength=0.0):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = base_rgba
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if emit_rgba is not None and emit_strength > 0.0:
        if "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = emit_rgba
            bsdf.inputs["Emission Strength"].default_value = emit_strength
        elif "Emission" in bsdf.inputs:
            bsdf.inputs["Emission"].default_value = emit_rgba
    return mat


def add_mesh_obj(name, bm, mat, smooth=True, parent=None, loc=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    if smooth:
        for p in mesh.polygons:
            p.use_smooth = True
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(mat)
    obj.location = loc
    obj.rotation_euler = rot
    obj.scale = scale
    if parent is not None:
        obj.parent = parent
    return obj


def loft_profile(bm, rings, cap_start=True, cap_end=True):
    """Build a watertight lofted mesh from rings of Vector((x, y, z)) points."""
    vert_rings = []
    for ring in rings:
        vert_rings.append([bm.verts.new(Vector(p)) for p in ring])
    n = len(vert_rings[0])
    for r in range(len(vert_rings) - 1):
        a = vert_rings[r]
        b = vert_rings[r + 1]
        for i in range(n):
            ni = (i + 1) % n
            try:
                bm.faces.new((a[i], a[ni], b[ni], b[i]))
            except ValueError:
                pass
    if cap_start and len(vert_rings[0]) >= 3:
        try:
            bm.faces.new(list(reversed(vert_rings[0])))
        except ValueError:
            pass
    if cap_end and len(vert_rings[-1]) >= 3:
        try:
            bm.faces.new(vert_rings[-1])
        except ValueError:
            pass
    return vert_rings


def add_cyl(bm, p0, p1, r0, r1, segs=12, cap=True):
    v0 = Vector(p0)
    v1 = Vector(p1)
    axis = v1 - v0
    length = axis.length
    if length < 1e-5:
        return
    z_dir = axis.normalized()
    up = Vector((0, 0, 1)) if abs(z_dir.z) < 0.92 else Vector((1, 0, 0))
    x_dir = up.cross(z_dir).normalized()
    y_dir = z_dir.cross(x_dir).normalized()
    r_a = []
    r_b = []
    for i in range(segs):
        ang = i * math.tau / segs
        ca, sa = math.cos(ang), math.sin(ang)
        d = x_dir * ca + y_dir * sa
        r_a.append(v0 + d * r0)
        r_b.append(v1 + d * r1)
    loft_profile(bm, [r_a, r_b], cap, cap)


def add_box(bm, center, size, rot_euler=(0, 0, 0)):
    mat = Matrix.Translation(Vector(center)) @ Euler(rot_euler).to_matrix().to_4x4() @ Matrix.Diagonal((size[0], size[1], size[2], 1.0))
    bmesh.ops.create_cube(bm, size=1.0, matrix=mat)


def export_glb(filepath, export_skins=False):
    bpy.ops.export_scene.gltf(
        filepath=filepath,
        export_format="GLB",
        export_yup=True,
        export_apply=not export_skins,
        export_materials="EXPORT",
        export_skins=export_skins,
        export_animations=False,
    )
    sz = os.path.getsize(filepath)
    print(f"EXPORTED: {filepath} ({sz:,} B)")


# ==============================================================================
# PART 1: 7 SCULPTED 3D ANIME / DARK-FANTASY WEAPONS
# Coordinate convention in Blender before glTF Y-up export:
#   Blender +Z -> glTF +Y (blade points along +Z in Blender = +Y in Godot!)
#   Blender -Y -> glTF +Z (cutting edge faces -Y / +Y cleanly in Godot)
#   Origin (0,0,0) = Right-hand palm center grip!
# ==============================================================================

def build_weapon_0_katana():
    reset_scene()
    m_steel = make_mat("katana_steel", (0.82, 0.88, 0.96, 1.0), metallic=0.92, roughness=0.14)
    m_spine = make_mat("katana_spine", (0.14, 0.16, 0.24, 1.0), metallic=0.85, roughness=0.28)
    m_glow = make_mat("blade_glow", (0.28, 0.92, 1.0, 1.0), metallic=0.2, roughness=0.15, emit_rgba=(0.24, 0.90, 1.0, 1.0), emit_strength=3.2)
    m_gold = make_mat("katana_gold", (0.90, 0.72, 0.34, 1.0), metallic=0.88, roughness=0.24)
    m_wrap = make_mat("katana_wrap", (0.09, 0.10, 0.16, 1.0), metallic=0.05, roughness=0.78)

    # Tsuka (wrapped oval handle with diamond ridges)
    bm_g = bmesh.new()
    rings = []
    for i in range(13):
        u = i / 12.0
        z = -0.24 + u * 0.31
        bulge = 1.0 + 0.10 * math.sin(u * math.pi * 10.0)
        rx = 0.0145 * bulge
        ry = 0.0215 * bulge
        curve_y = 0.006 * (u - 0.5) ** 2
        rings.append([(rx * math.cos(k * math.tau / 10), ry * math.sin(k * math.tau / 10) + curve_y, z) for k in range(10)])
    loft_profile(bm_g, rings)
    add_mesh_obj("Grip", bm_g, m_wrap)

    # Pommel (Kashira) + Collar (Fuchi & Habaki) + Sculpted 8-petal Eclipse Tsuba
    bm_gold = bmesh.new()
    add_cyl(bm_gold, (0, 0, -0.265), (0, 0, -0.235), 0.017, 0.019, 12)
    add_cyl(bm_gold, (0, 0, 0.058), (0, 0, 0.075), 0.021, 0.022, 12)
    # Habaki tapered brass blade collar
    loft_profile(bm_gold, [
        [(0, -0.024, 0.088), (0.012, -0.006, 0.088), (0.010, 0.022, 0.088), (0, 0.024, 0.088), (-0.010, 0.022, 0.088), (-0.012, -0.006, 0.088)],
        [(0, -0.022, 0.125), (0.009, -0.005, 0.125), (0.008, 0.019, 0.125), (0, 0.021, 0.125), (-0.008, 0.019, 0.125), (-0.009, -0.005, 0.125)],
    ])
    # Sculpted Eclipse Tsuba (8-lobe flower guard)
    t_bot, t_top = [], []
    for k in range(32):
        ang = k * math.tau / 32.0
        rad = 0.056 + 0.013 * math.cos(ang * 8.0)
        t_bot.append((rad * math.cos(ang) * 0.88, rad * math.sin(ang) * 1.12, 0.073))
        t_top.append((rad * math.cos(ang) * 0.84, rad * math.sin(ang) * 1.08, 0.089))
    loft_profile(bm_gold, [t_bot, t_top])
    add_mesh_obj("GoldFittings", bm_gold, m_gold, smooth=False)

    # Curved Shinogi-Zukuri Katana Blade (1.28m long, subtle authentic sori curve)
    bm_bl = bmesh.new()
    bm_sp = bmesh.new()
    bm_gl = bmesh.new()
    b_rings = []
    sp_rings = []
    gl_rings = []
    segs = 22
    for i in range(segs + 1):
        u = i / float(segs)
        z = 0.115 + u * 1.24
        sori = 0.052 * (u ** 1.85)  # curves backward toward +Y
        w_edge = 0.026 * (1.0 - 0.18 * u)
        if u > 0.86:
            tip_t = (u - 0.86) / 0.14
            w_edge *= (1.0 - 0.94 * (tip_t ** 1.4))
        thick = 0.0082 * (1.0 - 0.55 * u)
        edge_y = -w_edge + sori
        ridge_y = -0.002 * w_edge + sori
        back_y = 0.014 * (1.0 - 0.35 * u) + sori
        if u >= 0.995:
            p_tip = (0.0, back_y - 0.002, z + 0.015)
            b_rings.append([p_tip] * 6)
            gl_rings.append([p_tip] * 4)
        else:
            b_rings.append([
                (0.0, edge_y, z),
                (thick, ridge_y, z),
                (thick * 0.72, back_y, z),
                (0.0, back_y + 0.002, z),
                (-thick * 0.72, back_y, z),
                (-thick, ridge_y, z),
            ])
            # Glowing Hamon energy edge ribbon along cutting edge
            gl_rings.append([
                (0.0, edge_y - 0.0025, z),
                (thick * 0.48, edge_y + 0.009 * (1.0 - 0.5 * u), z),
                (0.0, edge_y + 0.011 * (1.0 - 0.5 * u), z),
                (-thick * 0.48, edge_y + 0.009 * (1.0 - 0.5 * u), z),
            ])
        if u <= 0.88:
            sp_rings.append([
                (thick * 0.82, ridge_y + 0.004, z),
                (thick * 0.82, back_y + 0.003, z),
                (-thick * 0.82, back_y + 0.003, z),
                (-thick * 0.82, ridge_y + 0.004, z),
            ])
    loft_profile(bm_bl, b_rings, True, False)
    loft_profile(bm_gl, gl_rings, True, False)
    loft_profile(bm_sp, sp_rings, True, True)
    add_mesh_obj("BladeSteel", bm_bl, m_steel, smooth=False)
    add_mesh_obj("BladeSpine", bm_sp, m_spine, smooth=False)
    add_mesh_obj("BladeHamonGlow", bm_gl, m_glow, smooth=True)

    export_glb(os.path.join(WEAPONS_DIR, "weapon_0_katana.glb"))


def build_weapon_1_twin_blades():
    reset_scene()
    m_steel = make_mat("twin_steel", (0.76, 0.84, 0.96, 1.0), metallic=0.90, roughness=0.16)
    m_dark = make_mat("twin_dark", (0.10, 0.11, 0.18, 1.0), metallic=0.65, roughness=0.35)
    m_gold = make_mat("twin_gold", (0.92, 0.70, 0.32, 1.0), metallic=0.88, roughness=0.22)
    m_glow = make_mat("blade_glow", (0.28, 0.94, 1.0, 1.0), metallic=0.1, roughness=0.12, emit_rgba=(0.28, 0.94, 1.0, 1.0), emit_strength=3.6)

    bm_g = bmesh.new()
    add_cyl(bm_g, (0, 0, -0.18), (0, 0, 0.08), 0.015, 0.018, 10)
    # Pommel ring for reverse/twin flair
    for i in range(12):
        a0 = i * math.tau / 12
        a1 = (i + 1) * math.tau / 12
        p0 = (0, 0.042 * math.cos(a0), -0.225 + 0.042 * math.sin(a0))
        p1 = (0, 0.042 * math.cos(a1), -0.225 + 0.042 * math.sin(a1))
        add_cyl(bm_g, p0, p1, 0.006, 0.006, 6, False)
    add_mesh_obj("TwinGrip", bm_g, m_dark)

    bm_gd = bmesh.new()
    # Swept forward twin fang guard
    add_box(bm_gd, (0, -0.025, 0.095), (0.026, 0.105, 0.022), (0.28, 0, 0))
    add_box(bm_gd, (0, 0.036, 0.075), (0.022, 0.055, 0.018), (-0.42, 0, 0))
    add_mesh_obj("TwinGuard", bm_gd, m_gold, smooth=False)

    # Aggressive curved tanto/ninjato saber blade (0.95m)
    bm_bl = bmesh.new()
    bm_gl = bmesh.new()
    b_rings, g_rings = [], []
    for i in range(19):
        u = i / 18.0
        z = 0.095 + u * 0.90
        curve = -0.042 * math.sin(u * math.pi * 0.92) + 0.035 * (u ** 2)
        w = 0.036 * (0.75 + 0.55 * math.sin(u * math.pi * 0.72)) * (1.0 - 0.95 * max(0.0, (u - 0.80) / 0.20) ** 1.3)
        th = 0.0095 * (1.0 - 0.6 * u)
        if u > 0.99:
            pt = (0, curve, z + 0.01)
            b_rings.append([pt] * 4)
            g_rings.append([pt] * 4)
        else:
            b_rings.append([(0, curve - w, z), (th, curve, z), (0, curve + w * 0.52, z), (-th, curve, z)])
            g_rings.append([(0, curve - w - 0.003, z), (th * 0.55, curve - w * 0.45, z), (0, curve - w * 0.35, z), (-th * 0.55, curve - w * 0.45, z)])
    loft_profile(bm_bl, b_rings, True, False)
    loft_profile(bm_gl, g_rings, True, False)
    add_mesh_obj("TwinBlade", bm_bl, m_steel, smooth=False)
    add_mesh_obj("TwinGlow", bm_gl, m_glow)

    export_glb(os.path.join(WEAPONS_DIR, "weapon_1_twin_blades.glb"))


def build_weapon_2_greatsword():
    reset_scene()
    m_dark = make_mat("gs_obsidian", (0.12, 0.13, 0.20, 1.0), metallic=0.82, roughness=0.28)
    m_steel = make_mat("gs_steel", (0.78, 0.84, 0.94, 1.0), metallic=0.92, roughness=0.16)
    m_gold = make_mat("gs_gold", (0.90, 0.68, 0.28, 1.0), metallic=0.88, roughness=0.22)
    m_glow = make_mat("blade_glow", (0.36, 0.90, 1.0, 1.0), metallic=0.15, roughness=0.12, emit_rgba=(0.36, 0.90, 1.0, 1.0), emit_strength=3.8)

    bm_grip = bmesh.new()
    add_cyl(bm_grip, (0, 0, -0.34), (0, 0, 0.12), 0.020, 0.024, 10)
    add_mesh_obj("GSGrip", bm_grip, m_dark)

    # Ornate winged crossguard + crystal pommel
    bm_guard = bmesh.new()
    add_box(bm_guard, (0, 0, 0.145), (0.056, 0.34, 0.058))
    for s in [-1, 1]:
        add_box(bm_guard, (0, s * 0.19, 0.19), (0.036, 0.16, 0.044), (s * 0.48, 0, 0))
        add_box(bm_guard, (0, s * 0.24, 0.245), (0.024, 0.095, 0.032), (s * 0.82, 0, 0))
    add_cyl(bm_guard, (0, 0, -0.40), (0, 0, -0.33), 0.006, 0.036, 6)
    add_mesh_obj("GSGuard", bm_guard, m_gold, smooth=False)

    # Massive double-beveled anime claymore blade (1.68m) with central glowing core channel
    bm_bl = bmesh.new()
    bm_core = bmesh.new()
    b_rings, c_rings = [], []
    for i in range(18):
        u = i / 17.0
        z = 0.16 + u * 1.54
        if u < 0.78:
            w = 0.105 * (1.0 - 0.15 * u) + 0.015 * math.sin(u * math.pi * 2.0)
        else:
            tt = (u - 0.78) / 0.22
            w = 0.092 * (1.0 - 0.98 * (tt ** 1.25))
        th = 0.024 * (1.0 - 0.55 * u)
        if u > 0.99:
            b_rings.append([(0, 0, z + 0.04)] * 6)
        else:
            b_rings.append([
                (0, -w, z), (th, -w * 0.48, z), (th, w * 0.48, z),
                (0, w, z), (-th, w * 0.48, z), (-th, -w * 0.48, z)
            ])
        if u <= 0.84:
            cw = 0.026 * (1.0 - 0.55 * u)
            ct = th + 0.0055
            c_rings.append([(0, -cw, z), (ct, 0, z), (0, cw, z), (-ct, 0, z)])
    loft_profile(bm_bl, b_rings, True, False)
    loft_profile(bm_core, c_rings, True, True)
    # Guard core gem
    bmesh.ops.create_icosphere(bm_core, subdivisions=1, radius=0.042, matrix=Matrix.Translation((0, 0, 0.155)) @ Matrix.Diagonal((0.75, 1.0, 1.35, 1.0)))
    add_mesh_obj("GSBlade", bm_bl, m_steel, smooth=False)
    add_mesh_obj("GSCoreGlow", bm_core, m_glow)

    # Dark fuller ribs along mid-blade
    bm_ribs = bmesh.new()
    for u in [0.18, 0.34, 0.50]:
        z = 0.16 + u * 1.54
        add_box(bm_ribs, (0, 0, z), (0.032, 0.145 * (1.0 - 0.25 * u), 0.028))
    add_mesh_obj("GSRibs", bm_ribs, m_dark, smooth=False)

    export_glb(os.path.join(WEAPONS_DIR, "weapon_2_greatsword.glb"))


def build_weapon_3_spear():
    reset_scene()
    m_shaft = make_mat("spear_shaft", (0.12, 0.15, 0.24, 1.0), metallic=0.65, roughness=0.35)
    m_steel = make_mat("spear_steel", (0.84, 0.90, 0.98, 1.0), metallic=0.92, roughness=0.14)
    m_gold = make_mat("spear_gold", (0.92, 0.74, 0.34, 1.0), metallic=0.88, roughness=0.22)
    m_glow = make_mat("blade_glow", (0.34, 0.94, 1.0, 1.0), metallic=0.1, roughness=0.12, emit_rgba=(0.34, 0.94, 1.0, 1.0), emit_strength=3.8)

    bm_sh = bmesh.new()
    add_cyl(bm_sh, (0, 0, -0.78), (0, 0, 1.24), 0.017, 0.020, 12)
    add_mesh_obj("SpearShaft", bm_sh, m_shaft)

    bm_gd = bmesh.new()
    for z in [-0.74, -0.25, 0.25, 1.15, 1.24]:
        add_cyl(bm_gd, (0, 0, z - 0.02), (0, 0, z + 0.02), 0.026, 0.026, 12)
    # Tail spike + crescent halberd side wings
    add_cyl(bm_gd, (0, 0, -0.94), (0, 0, -0.76), 0.002, 0.022, 6)
    for s in [-1, 1]:
        add_box(bm_gd, (0, s * 0.085, 1.31), (0.018, 0.145, 0.036), (s * 0.58, 0, 0))
        add_box(bm_gd, (0, s * 0.125, 1.40), (0.014, 0.095, 0.028), (s * 1.05, 0, 0))
    add_mesh_obj("SpearGold", bm_gd, m_gold, smooth=False)

    # Long leaf-shaped diamond spearhead (0.68m)
    bm_hd = bmesh.new()
    bm_gl = bmesh.new()
    rings, grings = [], []
    for i in range(13):
        u = i / 12.0
        z = 1.25 + u * 0.68
        w = 0.068 * math.sin(u * math.pi * 0.85) ** 0.75 * (1.0 - 0.98 * max(0.0, (u - 0.82) / 0.18))
        th = 0.018 * (1.0 - 0.85 * u)
        if u > 0.99:
            rings.append([(0, 0, z + 0.03)] * 4)
            grings.append([(0, 0, z + 0.01)] * 4)
        else:
            rings.append([(0, -w, z), (th, 0, z), (0, w, z), (-th, 0, z)])
            gw = w * 0.36
            grings.append([(0, -gw, z), (th + 0.004, 0, z), (0, gw, z), (-(th + 0.004), 0, z)])
    loft_profile(bm_hd, rings, True, False)
    loft_profile(bm_gl, grings, True, False)
    # Floating halo ring around collar
    for i in range(16):
        a0 = i * math.tau / 16
        a1 = (i + 1) * math.tau / 16
        add_cyl(bm_gl, (0.075 * math.cos(a0), 0.075 * math.sin(a0), 1.26), (0.075 * math.cos(a1), 0.075 * math.sin(a1), 1.26), 0.007, 0.007, 6, False)
    add_mesh_obj("SpearHead", bm_hd, m_steel, smooth=False)
    add_mesh_obj("SpearGlow", bm_gl, m_glow)

    export_glb(os.path.join(WEAPONS_DIR, "weapon_3_spear.glb"))


def build_weapon_4_scythe():
    reset_scene()
    m_shaft = make_mat("scythe_shaft", (0.11, 0.09, 0.18, 1.0), metallic=0.72, roughness=0.32)
    m_steel = make_mat("scythe_steel", (0.76, 0.82, 0.95, 1.0), metallic=0.92, roughness=0.15)
    m_gold = make_mat("scythe_gold", (0.88, 0.68, 0.34, 1.0), metallic=0.88, roughness=0.22)
    m_glow = make_mat("blade_glow", (0.68, 0.36, 1.0, 1.0), metallic=0.1, roughness=0.12, emit_rgba=(0.68, 0.36, 1.0, 1.0), emit_strength=3.8)

    # Gently sinuous scythe haft
    bm_sh = bmesh.new()
    s_rings = []
    for i in range(16):
        u = i / 15.0
        z = -0.75 + u * 2.05
        y_off = 0.045 * math.sin(u * math.pi * 1.45)
        r = 0.018 + 0.004 * u
        s_rings.append([(r * math.cos(k * math.tau / 10), y_off + r * math.sin(k * math.tau / 10), z) for k in range(10)])
    loft_profile(bm_sh, s_rings)
    add_mesh_obj("ScytheShaft", bm_sh, m_shaft)

    # Eclipse crescent head mount + counter-spike
    bm_gd = bmesh.new()
    add_cyl(bm_gd, (0, 0.02, 1.24), (0, 0.02, 1.40), 0.036, 0.044, 10)
    add_cyl(bm_gd, (0, 0.04, 1.32), (0, 0.26, 1.44), 0.024, 0.004, 6)
    add_cyl(bm_gd, (0, 0, -0.92), (0, 0, -0.74), 0.003, 0.024, 6)
    add_mesh_obj("ScytheMount", bm_gd, m_gold, smooth=False)

    # Sweeping wicked crescent reaper blade arcing forward toward -Y!
    bm_bl = bmesh.new()
    bm_gl = bmesh.new()
    b_rings, g_rings = [], []
    for i in range(21):
        u = i / 20.0
        ang = -0.25 + u * 1.72  # sweeps forward (-Y) and then curves downward (-Z)
        cy = 0.02 - 0.92 * math.sin(ang) * (0.38 + 0.62 * u)
        cz = 1.36 + 0.22 * math.sin(u * math.pi * 0.82) - 0.56 * (u ** 2.15)
        bw = 0.145 * (1.0 - 0.82 * (u ** 1.65))
        th = 0.015 * (1.0 - 0.72 * u)
        # Edge points inward/downward (-Z/+Y)
        if u > 0.99:
            pt = (0, cy - 0.04, cz - 0.04)
            b_rings.append([pt] * 4)
            g_rings.append([pt] * 4)
        else:
            b_rings.append([
                (0, cy + bw * 0.28, cz - bw),
                (th, cy, cz - bw * 0.22),
                (0, cy - bw * 0.16, cz + bw * 0.28),
                (-th, cy, cz - bw * 0.22),
            ])
            g_rings.append([
                (0, cy + bw * 0.30, cz - bw - 0.008),
                (th * 0.55, cy + bw * 0.18, cz - bw * 0.68),
                (0, cy + bw * 0.14, cz - bw * 0.60),
                (-th * 0.55, cy + bw * 0.18, cz - bw * 0.68),
            ])
    loft_profile(bm_bl, b_rings, True, False)
    loft_profile(bm_gl, g_rings, True, False)
    # Floating eclipse ring at mount
    for i in range(18):
        a0 = i * math.tau / 18
        a1 = (i + 1) * math.tau / 18
        add_cyl(bm_gl, (0, 0.02 + 0.12 * math.cos(a0), 1.32 + 0.12 * math.sin(a0)),
                (0, 0.02 + 0.12 * math.cos(a1), 1.32 + 0.12 * math.sin(a1)), 0.009, 0.009, 6, False)
    add_mesh_obj("ScytheBlade", bm_bl, m_steel, smooth=False)
    add_mesh_obj("ScytheGlow", bm_gl, m_glow)

    export_glb(os.path.join(WEAPONS_DIR, "weapon_4_scythe.glb"))


def build_weapon_5_staff():
    """Ruyi Jingu Bang inspired by Ref #6 Black Myth: Wukong — dark engraved rod + ornate gold bands + fiery glowing ends!"""
    reset_scene()
    m_rod = make_mat("staff_ebony", (0.10, 0.08, 0.11, 1.0), metallic=0.72, roughness=0.34)
    m_gold = make_mat("staff_gold", (0.94, 0.72, 0.26, 1.0), metallic=0.90, roughness=0.20)
    m_glow = make_mat("blade_glow", (1.0, 0.42, 0.08, 1.0), metallic=0.1, roughness=0.15, emit_rgba=(1.0, 0.38, 0.06, 1.0), emit_strength=4.5)

    bm_rod = bmesh.new()
    add_cyl(bm_rod, (0, 0, -0.78), (0, 0, 1.12), 0.021, 0.021, 14)
    add_mesh_obj("StaffRod", bm_rod, m_rod)

    bm_gd = bmesh.new()
    # Decorative gold cloud bands at both ends & center grip
    for z in [-0.76, -0.62, -0.46, 0.0, 0.78, 0.94, 1.08]:
        r = 0.032 if abs(z) > 0.65 else 0.026
        add_cyl(bm_gd, (0, 0, z - 0.028), (0, 0, z + 0.028), r, r, 14)
    # Flared dragon-crown ferrules at both tips
    add_cyl(bm_gd, (0, 0, 1.08), (0, 0, 1.24), 0.028, 0.042, 12)
    add_cyl(bm_gd, (0, 0, -0.92), (0, 0, -0.76), 0.040, 0.028, 12)
    add_mesh_obj("StaffGold", bm_gd, m_gold)

    # Molten ember glowing cores & flames at both tips (Ref #6 Wukong fiery staff look!)
    bm_gl = bmesh.new()
    add_cyl(bm_gl, (0, 0, 0.80), (0, 0, 1.28), 0.025, 0.036, 10)
    add_cyl(bm_gl, (0, 0, -0.96), (0, 0, -0.48), 0.034, 0.024, 10)
    bmesh.ops.create_icosphere(bm_gl, subdivisions=2, radius=0.045, matrix=Matrix.Translation((0, 0, 1.29)) @ Matrix.Diagonal((1.0, 1.0, 1.5, 1.0)))
    bmesh.ops.create_icosphere(bm_gl, subdivisions=2, radius=0.042, matrix=Matrix.Translation((0, 0, -0.97)) @ Matrix.Diagonal((1.0, 1.0, 1.4, 1.0)))
    add_mesh_obj("StaffEmberGlow", bm_gl, m_glow)

    export_glb(os.path.join(WEAPONS_DIR, "weapon_5_staff.glb"))


def build_weapon_6_chakram():
    reset_scene()
    m_steel = make_mat("chakram_steel", (0.82, 0.88, 0.98, 1.0), metallic=0.92, roughness=0.14)
    m_gold = make_mat("chakram_gold", (0.92, 0.74, 0.34, 1.0), metallic=0.88, roughness=0.22)
    m_glow = make_mat("blade_glow", (0.34, 0.94, 1.0, 1.0), metallic=0.1, roughness=0.12, emit_rgba=(0.34, 0.94, 1.0, 1.0), emit_strength=3.8)

    bm_gd = bmesh.new()
    add_cyl(bm_gd, (0, 0, -0.14), (0, 0, 0.14), 0.017, 0.017, 10)
    # Cross spokes holding the outer astral wheel
    for k in range(3):
        ang = k * math.tau / 3.0
        add_cyl(bm_gd, (0, 0, 0.34), (0, 0.36 * math.cos(ang), 0.34 + 0.36 * math.sin(ang)), 0.012, 0.010, 6)
    add_mesh_obj("ChakramHub", bm_gd, m_gold)

    # Outer razor beveled ring + 6 aerodynamic crescent saw-teeth
    bm_bl = bmesh.new()
    bm_gl = bmesh.new()
    segs = 36
    ring_pts = []
    gl_pts = []
    cz = 0.36
    R_out = 0.44
    R_in = 0.35
    for i in range(segs + 1):
        ang = (i % segs) * math.tau / segs
        ca, sa = math.cos(ang), math.sin(ang)
        ring_pts.append([
            (0.0, R_out * ca, cz + R_out * sa),
            (0.015, (R_out * 0.55 + R_in * 0.45) * ca, cz + (R_out * 0.55 + R_in * 0.45) * sa),
            (0.0, R_in * ca, cz + R_in * sa),
            (-0.015, (R_out * 0.55 + R_in * 0.45) * ca, cz + (R_out * 0.55 + R_in * 0.45) * sa),
        ])
        gl_pts.append([
            (0.0, (R_in - 0.025) * ca, cz + (R_in - 0.025) * sa),
            (0.008, (R_in - 0.005) * ca, cz + (R_in - 0.005) * sa),
            (0.0, (R_in + 0.012) * ca, cz + (R_in + 0.012) * sa),
            (-0.008, (R_in - 0.005) * ca, cz + (R_in - 0.005) * sa),
        ])
    loft_profile(bm_bl, ring_pts, False, False)
    loft_profile(bm_gl, gl_pts, False, False)
    # 6 swept crescent blades around circumference
    for k in range(6):
        ang = k * math.tau / 6.0
        a2 = ang + 0.46
        p_base = Vector((0, R_out * math.cos(ang), cz + R_out * math.sin(ang)))
        p_mid = Vector((0, (R_out + 0.085) * math.cos(ang + 0.22), cz + (R_out + 0.085) * math.sin(ang + 0.22)))
        p_tip = Vector((0, (R_out + 0.145) * math.cos(a2), cz + (R_out + 0.145) * math.sin(a2)))
        loft_profile(bm_bl, [
            [(0.012, p_base.y, p_base.z), (0, p_base.y * 0.94, p_base.z), (-0.012, p_base.y, p_base.z)],
            [(0.008, p_mid.y, p_mid.z), (0, p_mid.y * 0.96, p_mid.z), (-0.008, p_mid.y, p_mid.z)],
            [(0.0, p_tip.y, p_tip.z)] * 3,
        ], True, False)
    add_mesh_obj("ChakramWheel", bm_bl, m_steel, smooth=False)
    add_mesh_obj("ChakramGlow", bm_gl, m_glow)

    export_glb(os.path.join(WEAPONS_DIR, "weapon_6_chakram.glb"))


# ==============================================================================
# PART 2: 3 CINEMATIC 3D ARENA MAPS (R_SAFE = 25.5m COMPLETELY CLEAR CENTER!)
# Note: Blender +Y = Godot -Z (NORTH / BOSS GATE!), Blender -Y = Godot +Z (SOUTH / CAMERA!)
# Keep South (+Z in Godot / -Y in Blender) LOW & OPEN so camera is NEVER obstructed!
# ==============================================================================

def add_rock_crag(bm, center, radius_xy, height, tilt_euler, rng, detail=6):
    """Organic faceted cliff/obsidian boulder with flat base and jagged silhouette."""
    rings = []
    segs = detail
    for lvl in range(5):
        u = lvl / 4.0
        r = radius_xy * (1.12 - 0.72 * (u ** 1.35))
        if lvl == 4:
            r = radius_xy * 0.14
        ring = []
        for k in range(segs):
            ang = k * math.tau / segs + lvl * 0.18
            jitter = 0.78 + 0.44 * rng.random()
            px = r * jitter * math.cos(ang)
            py = r * jitter * math.sin(ang)
            pz = u * height + (rng.uniform(-0.18, 0.22) * height if 0 < lvl < 4 else 0.0)
            v = Euler(tilt_euler).to_matrix() @ Vector((px, py, pz)) + Vector(center)
            ring.append(v)
        rings.append(ring)
    loft_profile(bm, rings, True, True)


def add_ruin_pillar(bm, cx, cy, height, radius, broken=False, rng=None):
    """Fluted classical stone ruin pillar with pedestal and optional diagonal fracture top."""
    # Stepped octagonal base
    add_cyl(bm, (cx, cy, -0.35), (cx, cy, 0.55), radius * 1.42, radius * 1.32, 8)
    add_cyl(bm, (cx, cy, 0.55), (cx, cy, 1.05), radius * 1.24, radius * 1.08, 10)
    # Fluted shaft
    segs = 16
    rings = []
    levels = 6
    slope_ang = rng.uniform(0, math.tau) if rng else 0.0
    for lv in range(levels):
        u = lv / float(levels - 1)
        z_base = 1.05 + u * (height - 1.05)
        ring = []
        for k in range(segs):
            ang = k * math.tau / segs
            flute = 1.0 - 0.055 * (k % 2)
            r = radius * (1.0 - 0.10 * u) * flute
            z = z_base
            if broken and lv == levels - 1:
                z += math.cos(ang - slope_ang) * radius * 1.35 + (rng.uniform(-0.18, 0.18) if rng else 0.0)
            ring.append((cx + r * math.cos(ang), cy + r * math.sin(ang), z))
        rings.append(ring)
    loft_profile(bm, rings, True, True)
    if not broken:
        add_cyl(bm, (cx, cy, height), (cx, cy, height + 0.55), radius * 0.96, radius * 1.36, 8)
        add_box(bm, (cx, cy, height + 0.82), (radius * 2.6, radius * 2.6, 0.52))


def build_map_0_eclipse_ruins():
    """Ref #4 Bleak Faith: Weathered Ruined Stone Temple Columns + Grand North Arch + Shattered Blue Planet!"""
    reset_scene()
    rng = random.Random(404)

    m_stone = make_mat("ruin_stone", (0.20, 0.24, 0.32, 1.0), metallic=0.06, roughness=0.86)
    m_dark_stone = make_mat("ruin_dark", (0.11, 0.14, 0.21, 1.0), metallic=0.10, roughness=0.82)
    m_gold = make_mat("ruin_trim", (0.64, 0.52, 0.34, 1.0), metallic=0.68, roughness=0.40)
    m_cyan_glow = make_mat("eclipse_cyan_glow", (0.22, 0.88, 1.0, 1.0), metallic=0.05, roughness=0.2, emit_rgba=(0.20, 0.86, 1.0, 1.0), emit_strength=3.6)
    m_planet = make_mat("shattered_planet", (0.14, 0.44, 0.62, 1.0), metallic=0.05, roughness=0.72, emit_rgba=(0.06, 0.28, 0.46, 1.0), emit_strength=0.65)
    m_planet_core = make_mat("planet_core_glow", (0.42, 0.96, 1.0, 1.0), metallic=0.0, roughness=0.1, emit_rgba=(0.32, 0.95, 1.0, 1.0), emit_strength=5.2)

    bm_stone = bmesh.new()
    bm_dark = bmesh.new()
    bm_gold = bmesh.new()
    bm_glow = bmesh.new()

    # 1. Outer cracked stone plaza rim stones (R = 25.0m..30.5m, flush around combat ring, zero blocking!)
    for i in range(36):
        ang = i * math.tau / 36.0
        r_mid = 26.8 + rng.uniform(-0.4, 0.7)
        cx, cy = r_mid * math.cos(ang), r_mid * math.sin(ang)
        slab_h = rng.uniform(0.35, 0.85)
        add_box(bm_dark, (cx, cy, slab_h * 0.5 - 0.15), (4.6, 2.8, slab_h), (rng.uniform(-0.04, 0.04), rng.uniform(-0.04, 0.04), ang + math.pi * 0.5))

    # 2. Majestic Perimeter Ruined Columns (14 pillars, concentrated North/East/West; South side low broken stumps for clean camera!)
    for i in range(14):
        ang = math.radians(-165 + i * (330.0 / 13.0))
        # In Blender: +Y is North (Godot -Z), -Y is South (Godot +Z)
        r = 28.8 + (2.4 if i % 2 == 1 else 0.0)
        cx, cy = r * math.cos(ang), r * math.sin(ang)
        if abs(cx) < 5.5 and cy > 22.0:
            continue  # Leave clean sightline for North Boss Gate!
        is_south = cy < -14.0
        if is_south:
            # Low atmospheric broken column stubs on South camera side (max 2.6m)
            add_ruin_pillar(bm_stone, cx, cy, rng.uniform(1.4, 2.5), 1.05, True, rng)
        else:
            broken = (i % 3 != 0)
            h = rng.uniform(7.5, 14.5) if broken else rng.uniform(14.5, 19.5)
            add_ruin_pillar(bm_stone, cx, cy, h, rng.uniform(1.05, 1.38), broken, rng)
            if broken and rng.random() < 0.55:
                # Fallen broken column drum lying nearby
                add_cyl(bm_dark, (cx + rng.uniform(-3.0, 3.0), cy + rng.uniform(-2.0, 2.0), 0.7),
                        (cx + rng.uniform(-5.5, 5.5), cy + rng.uniform(-4.0, 4.0), 0.85), 0.95, 0.92, 10)

    # 3. Grand Ruined North Temple Gate (Boss Arrival Portal at Blender +Y = 27.5m -> Godot -Z = -27.5m!)
    for s in [-1, 1]:
        add_ruin_pillar(bm_stone, s * 5.2, 27.6, 16.5, 1.45, False, rng)
        add_box(bm_dark, (s * 5.2, 27.6, 1.2), (3.8, 3.8, 2.4))
        # Cyan sanctuary brazier crystals flanking the North Gate
        add_cyl(bm_gold, (s * 7.8, 25.4, 0.0), (s * 7.8, 25.4, 2.2), 0.72, 0.52, 8)
        bmesh.ops.create_icosphere(bm_glow, subdivisions=1, radius=0.58, matrix=Matrix.Translation((s * 7.8, 25.4, 3.0)) @ Matrix.Diagonal((0.7, 0.7, 1.65, 1.0)))
    # Broken gothic lintel arch above North Gate
    add_box(bm_stone, (-2.6, 27.6, 17.8), (6.4, 2.6, 2.1), (0, 0.14, 0))
    add_box(bm_stone, (2.9, 27.6, 17.5), (5.8, 2.6, 2.0), (0, -0.16, 0))
    add_box(bm_gold, (0.0, 27.0, 16.6), (11.8, 0.55, 0.45))

    # 4. Distant Ruined Castle Spires & Floating Chasm Rocks (North-West / North-East skyline silhouette)
    for cx, cy, h, rad in [(-42, 46, 28, 4.2), (44, 48, 25, 3.8), (-54, 18, 22, 3.4), (56, 22, 24, 3.6)]:
        add_rock_crag(bm_dark, (cx, cy, -6.0), rad * 2.2, h, (0, 0, rng.uniform(0, 3)), rng, 7)
        add_ruin_pillar(bm_stone, cx, cy, h + 8.0, rad * 0.42, True, rng)

    # Floating cyan-charged rune boulders hovering outside arena chasm
    for k in range(10):
        ang = math.radians(-20 + k * 22.0)
        r = 35.0 + rng.uniform(2.0, 12.0)
        z = rng.uniform(5.5, 17.5)
        add_rock_crag(bm_dark, (r * math.cos(ang), r * math.sin(ang), z), rng.uniform(1.1, 2.3), rng.uniform(2.2, 4.2),
                      (rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3), rng.uniform(0, 3)), rng, 6)

    add_mesh_obj("RuinMasonry", bm_stone, m_stone, smooth=False)
    add_mesh_obj("RuinDarkRocks", bm_dark, m_dark_stone, smooth=False)
    add_mesh_obj("RuinGoldTrim", bm_gold, m_gold, smooth=False)
    add_mesh_obj("RuinCyanCrystals", bm_glow, m_cyan_glow, smooth=True)

    # 5. ICONIC SHATTERED BLUE PLANET / MOON AT NORTH HORIZON (Ref #4 Centerpiece!)
    p_center = Vector((0.0, 96.0, 26.0))
    p_rad = 36.0
    bm_pl = bmesh.new()
    # Left & Right split hemispheres separated by a dramatic jagged glowing chasm!
    for side in [-1, 1]:
        bm_half = bmesh.new()
        bmesh.ops.create_icosphere(bm_half, subdivisions=3, radius=p_rad)
        # Keep vertices on one side of a tilted diagonal split plane (normal = (0.94, 0, -0.34))
        del_verts = []
        for v in bm_half.verts:
            proj = v.co.x * 0.92 - v.co.z * 0.39
            if (side < 0 and proj > -2.8) or (side > 0 and proj < 3.4):
                del_verts.append(v)
            else:
                # Subtle lunar craters/relief
                n_val = math.sin(v.co.x * 0.18) * math.cos(v.co.z * 0.21) * 1.15
                v.co += v.co.normalized() * n_val
                v.co += p_center + Vector((side * 2.2, 0.0, side * -1.4))
        bmesh.ops.delete(bm_half, geom=del_verts, context="VERTS")
        # Merge into planet mesh
        m_tmp = bpy.data.meshes.new("tmp_h")
        bm_half.to_mesh(m_tmp)
        bm_half.free()
        bm_pl.from_mesh(m_tmp)
        bpy.data.meshes.remove(m_tmp)
    # Floating dark shattered planet fragments drifting inside the glowing rift!
    for f_i in range(14):
        t = (f_i / 13.0) - 0.5
        fx = p_center.x + t * 14.0 + rng.uniform(-3.8, 3.8)
        fy = p_center.y - rng.uniform(2.0, 14.0)
        fz = p_center.z + t * 34.0 + rng.uniform(-3.0, 3.0)
        add_rock_crag(bm_pl, (fx, fy, fz), rng.uniform(1.8, 4.6), rng.uniform(2.4, 5.8),
                      (rng.uniform(-0.8, 0.8), rng.uniform(-0.8, 0.8), rng.uniform(0, 3)), rng, 6)
    add_mesh_obj("ShatteredPlanet", bm_pl, m_planet, smooth=False)

    # Radiant cyan core & rift energy orb inside the shattered planet!
    bm_core = bmesh.new()
    bmesh.ops.create_icosphere(bm_core, subdivisions=2, radius=7.5, matrix=Matrix.Translation((0.0, 91.0, 22.0)))
    bmesh.ops.create_icosphere(bm_core, subdivisions=2, radius=14.0, matrix=Matrix.Translation((0.0, 99.0, 26.0)) @ Matrix.Diagonal((0.35, 0.35, 2.2, 1.0)) @ Euler((0, -0.38, 0)).to_matrix().to_4x4())
    add_mesh_obj("PlanetCore", bm_core, m_planet_core, smooth=True)

    export_glb(os.path.join(MAPS_DIR, "map_0.glb"))


def build_map_3_volcanic_crater():
    """Ref #1 DMC5: Glossy Fractured Obsidian Pit Crater + Radiant Magenta/Crimson Magma Crystals!"""
    reset_scene()
    rng = random.Random(105)

    m_obsidian = make_mat("crater_obsidian", (0.08, 0.09, 0.13, 1.0), metallic=0.28, roughness=0.22)
    m_basalt = make_mat("crater_basalt", (0.15, 0.13, 0.16, 1.0), metallic=0.12, roughness=0.72)
    m_magma = make_mat("crater_magma_glow", (1.0, 0.34, 0.56, 1.0), metallic=0.05, roughness=0.14, emit_rgba=(1.0, 0.28, 0.52, 1.0), emit_strength=4.2)
    m_ember = make_mat("crater_ember_glow", (1.0, 0.42, 0.12, 1.0), metallic=0.05, roughness=0.18, emit_rgba=(1.0, 0.36, 0.08, 1.0), emit_strength=3.6)

    bm_obs = bmesh.new()
    bm_bas = bmesh.new()
    bm_mag = bmesh.new()
    bm_emb = bmesh.new()

    # 1. Iconic Fractured Dark Glossy Obsidian Slabs Tilting Up Around Crater Rim (Ref #1!)
    for i in range(28):
        ang = i * math.tau / 28.0
        r = 26.8 + rng.uniform(-0.5, 1.2)
        cx, cy = r * math.cos(ang), r * math.sin(ang)
        is_south = cy < -14.0
        slab_len = rng.uniform(3.2, 5.4) if is_south else rng.uniform(5.5, 11.5)
        slab_w = rng.uniform(3.2, 5.2)
        slab_t = rng.uniform(1.1, 2.2)
        tilt_out = rng.uniform(0.24, 0.46) if is_south else rng.uniform(0.45, 0.82)
        # Rotate slab so it leans dramatically outward/upward around the circular crater
        rot = Euler((0, 0, ang + math.pi * 0.5)).to_matrix() @ Euler((tilt_out, rng.uniform(-0.18, 0.18), 0)).to_matrix()
        mat = Matrix.Translation((cx, cy, slab_len * 0.24 - 0.6)) @ rot.to_4x4() @ Matrix.Diagonal((slab_w, slab_t, slab_len, 1.0))
        bmesh.ops.create_cube(bm_obs, size=1.0, matrix=mat)
        # Glowing magma seam peeking from beneath fractured slabs!
        if i % 2 == 0:
            add_box(bm_emb, (cx * 0.97, cy * 0.97, 0.18), (3.8, 0.45, 0.32), (0, 0, ang + math.pi * 0.5))

    # 2. Outer Volcanic Ridge Cliffs & Jagged Spires (North, East, West — South kept low!)
    for i in range(18):
        ang = math.radians(-150 + i * (300.0 / 17.0))
        r = 38.0 + rng.uniform(2.0, 14.0)
        cx, cy = r * math.cos(ang), r * math.sin(ang)
        if cy < -18.0:
            continue
        h = rng.uniform(14.0, 32.0)
        add_rock_crag(bm_bas, (cx, cy, -3.0), rng.uniform(4.5, 8.8), h, (rng.uniform(-0.18, 0.18), rng.uniform(-0.18, 0.18), ang), rng, 7)

    # 3. Radiant Pink-Crimson Volcanic Crystal Clusters (Ref #1 Center Glow Palette!)
    for i in range(12):
        ang = math.radians(-20 + i * 20.0)
        r = 29.5 + rng.uniform(0.5, 5.0)
        cx, cy = r * math.cos(ang), r * math.sin(ang)
        for s in range(3):
            sh = rng.uniform(4.2, 10.5)
            sr = rng.uniform(0.55, 1.25)
            ox = cx + rng.uniform(-1.8, 1.8)
            oy = cy + rng.uniform(-1.8, 1.8)
            tilt = (rng.uniform(-0.35, 0.35), rng.uniform(-0.35, 0.35), rng.uniform(0, math.tau))
            add_rock_crag(bm_mag if s % 2 == 0 else bm_emb, (ox, oy, -0.4), sr, sh, tilt, rng, 5)

    # 4. Floating Obsidian Shards Levitating Above Crater Rim (Ref #1 levitating shards!)
    for k in range(16):
        ang = rng.uniform(-0.35, math.pi + 0.35)
        r = 27.5 + rng.uniform(0.0, 12.0)
        z = rng.uniform(4.5, 18.0)
        add_rock_crag(bm_obs, (r * math.cos(ang), r * math.sin(ang), z), rng.uniform(0.65, 1.6), rng.uniform(1.5, 3.8),
                      (rng.uniform(-0.7, 0.7), rng.uniform(-0.7, 0.7), rng.uniform(0, 3)), rng, 5)

    add_mesh_obj("CraterObsidian", bm_obs, m_obsidian, smooth=False)
    add_mesh_obj("CraterBasaltCliffs", bm_bas, m_basalt, smooth=False)
    add_mesh_obj("CraterCrystals", bm_mag, m_magma, smooth=False)
    add_mesh_obj("CraterMagmaSeams", bm_emb, m_ember, smooth=False)

    export_glb(os.path.join(MAPS_DIR, "map_3.glb"))


def add_winter_tree(bm, base_pos, height, rng):
    """Stylized Black Myth: Wukong gnarled dark winter tree silhouette (outer perimeter only!)."""
    p0 = Vector(base_pos)
    p1 = p0 + Vector((rng.uniform(-0.5, 0.5), rng.uniform(-0.5, 0.5), height * 0.42))
    p2 = p1 + Vector((rng.uniform(-0.9, 0.9), rng.uniform(-0.7, 0.7), height * 0.36))
    add_cyl(bm, p0, p1, 0.42, 0.28, 7)
    add_cyl(bm, p1, p2, 0.28, 0.16, 6)
    for b in range(4):
        ang = b * math.tau / 4.0 + rng.uniform(-0.3, 0.3)
        start = p1.lerp(p2, rng.uniform(0.35, 1.0))
        mid = start + Vector((math.cos(ang) * 2.2, math.sin(ang) * 2.2, rng.uniform(0.8, 2.0)))
        tip = mid + Vector((math.cos(ang + 0.35) * 1.9, math.sin(ang + 0.35) * 1.9, rng.uniform(0.4, 1.4)))
        add_cyl(bm, start, mid, 0.14, 0.075, 5)
        add_cyl(bm, mid, tip, 0.075, 0.025, 4)


def build_map_6_snow_lightning():
    """Ref #6 Black Myth: Wukong: Ink-Wash Snowy Crag Peaks + Gnarled Winter Trees + Glacial Runestones!"""
    reset_scene()
    rng = random.Random(606)

    m_rock = make_mat("snow_dark_rock", (0.12, 0.14, 0.18, 1.0), metallic=0.08, roughness=0.84)
    m_snow = make_mat("snow_cap", (0.86, 0.91, 0.97, 1.0), metallic=0.02, roughness=0.62)
    m_bark = make_mat("winter_bark", (0.07, 0.07, 0.09, 1.0), metallic=0.04, roughness=0.90)
    m_ice_glow = make_mat("glacial_glow", (0.44, 0.88, 1.0, 1.0), metallic=0.10, roughness=0.14, emit_rgba=(0.38, 0.84, 1.0, 1.0), emit_strength=3.6)

    bm_rock = bmesh.new()
    bm_snow = bmesh.new()
    bm_bark = bmesh.new()
    bm_ice = bmesh.new()

    # 1. Outer Snowy Stone Perimeter Ridge (R = 26.2m..33m, low at South!)
    for i in range(24):
        ang = i * math.tau / 24.0
        r = 27.6 + rng.uniform(-0.5, 1.8)
        cx, cy = r * math.cos(ang), r * math.sin(ang)
        if abs(cx) < 5.5 and cy > 20.0:
            continue
        is_south = cy < -14.0
        h = rng.uniform(0.9, 2.1) if is_south else rng.uniform(2.6, 5.8)
        rad = rng.uniform(2.2, 3.8)
        add_rock_crag(bm_rock, (cx, cy, -0.5), rad, h, (rng.uniform(-0.15, 0.15), rng.uniform(-0.15, 0.15), ang), rng, 6)
        # Bright snow blanket cap atop each dark crag
        add_rock_crag(bm_snow, (cx, cy, h * 0.56), rad * 0.88, h * 0.48, (0, 0, ang), rng, 6)

    # 2. Towering Ink-Wash Mountain Peaks Encircling North/East/West Horizon!
    for i in range(16):
        ang = math.radians(-15 + i * (210.0 / 15.0))
        r = 46.0 + rng.uniform(4.0, 22.0)
        cx, cy = r * math.cos(ang), r * math.sin(ang)
        h = rng.uniform(24.0, 48.0)
        rad = rng.uniform(8.5, 15.5)
        add_rock_crag(bm_rock, (cx, cy, -4.0), rad, h, (rng.uniform(-0.12, 0.12), rng.uniform(-0.12, 0.12), ang), rng, 7)
        add_rock_crag(bm_snow, (cx, cy, h * 0.42), rad * 0.72, h * 0.62, (0, 0, ang), rng, 6)

    # 3. 6 Sparse Gnarled Black Winter Trees on North/East/West Perimeter (ZERO on South camera side!)
    for ang_deg in [18, 48, 128, 156, 185, -8]:
        ang = math.radians(ang_deg)
        r = 30.5 + rng.uniform(0.0, 3.0)
        add_winter_tree(bm_bark, (r * math.cos(ang), r * math.sin(ang), -0.2), rng.uniform(6.5, 9.5), rng)

    # 4. North Glacial Torii / Monolith Boss Gate + Glowing Ice Runestones
    for s in [-1, 1]:
        add_rock_crag(bm_rock, (s * 5.6, 28.0, -0.5), 2.1, 13.5, (0, -s * 0.14, 0), rng, 6)
        add_rock_crag(bm_ice, (s * 4.4, 26.8, 1.5), 0.75, 7.2, (0, s * 0.22, 0), rng, 5)
    for k in range(6):
        ang = math.radians(25 + k * 26.0)
        r = 28.5
        add_rock_crag(bm_ice, (r * math.cos(ang), r * math.sin(ang), 0.0), 0.62, rng.uniform(3.2, 6.4), (rng.uniform(-0.2, 0.2), rng.uniform(-0.2, 0.2), ang), rng, 5)

    add_mesh_obj("SummitDarkRocks", bm_rock, m_rock, smooth=False)
    add_mesh_obj("SummitSnowCaps", bm_snow, m_snow, smooth=True)
    add_mesh_obj("WinterTrees", bm_bark, m_bark, smooth=False)
    add_mesh_obj("GlacialCrystals", bm_ice, m_ice_glow, smooth=False)

    export_glb(os.path.join(MAPS_DIR, "map_6.glb"))


# ==============================================================================
# PART 3: DARK FANTASY ARMORED BOSS 3D RIGGED TO UAL1 ARMATURE + SPRING-BONE CAPE!
# Matches 100% of AnimeAvatar's 20 humanoid bones + cape spring-bones!
# ==============================================================================

def build_dark_fantasy_boss():
    reset_scene()
    bpy.ops.import_scene.gltf(filepath=UAL_GLB)
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")

    # Remove all old actions/NLA/meshes from UAL1 import — keep only the clean Rigify armature!
    for act in list(bpy.data.actions):
        bpy.data.actions.remove(act, do_unlink=True)
    if arm.animation_data:
        for tr in list(arm.animation_data.nla_tracks):
            arm.animation_data.nla_tracks.remove(tr)
        arm.animation_data.action = None
    for obj in list(bpy.data.objects):
        if obj.type == "MESH":
            bpy.data.objects.remove(obj, do_unlink=True)

    # Add 3 Spring-Bone Cape chains attached to DEF-spine.003 (upper chest) so cloak billows dynamically!
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm.data.edit_bones
    upper_ch = eb.get("DEF-spine.003") or eb.get("DEF-spine.002") or eb.get("DEF-hips")
    chest_tail = upper_ch.tail.copy()
    cape_specs = [
        ("cape_l", -0.20, 0.16),
        ("cape_c", 0.00, 0.19),
        ("cape_r", 0.20, 0.16),
    ]
    for cname, cx, cy in cape_specs:
        parent_b = upper_ch
        prev_pt = Vector((cx, chest_tail.y + cy, chest_tail.z - 0.04))
        for seg in range(3):
            b = eb.new(f"{cname}_{seg}")
            b.parent = parent_b
            b.head = prev_pt
            nxt = prev_pt + Vector((cx * 0.22, 0.06, -0.40))
            b.tail = nxt
            parent_b = b
            prev_pt = nxt
    bpy.ops.object.mode_set(mode="OBJECT")

    # Inspect bone positions in armature space to fit armor perfectly onto the real skeleton!
    def b_head(name):
        b = arm.data.bones.get(name)
        return b.head_local.copy() if b else Vector((0, 0, 1))

    def b_tail(name):
        b = arm.data.bones.get(name)
        return b.tail_local.copy() if b else Vector((0, 0, 1.2))

    def b_mid(name, t=0.5):
        return b_head(name).lerp(b_tail(name), t)

    # Dark Fantasy Boss Materials (Bleak Faith x Astral Chain dark ornate knight!)
    m_plate = make_mat("boss_plate", (0.14, 0.13, 0.19, 1.0), metallic=0.82, roughness=0.28)
    m_steel = make_mat("boss_steel", (0.34, 0.36, 0.46, 1.0), metallic=0.88, roughness=0.22)
    m_gold = make_mat("boss_gold", (0.86, 0.65, 0.28, 1.0), metallic=0.88, roughness=0.24)
    m_cloth = make_mat("boss_cape_cloth", (0.16, 0.04, 0.09, 1.0), metallic=0.05, roughness=0.78)
    m_glow = make_mat("boss_glow_core", (1.0, 0.22, 0.30, 1.0), metallic=0.10, roughness=0.12, emit_rgba=(1.0, 0.18, 0.28, 1.0), emit_strength=4.6)

    parts = []

    def make_rigged_part(name, bm, mat, bone_weights, smooth=False):
        obj = add_mesh_obj(name, bm, mat, smooth=smooth)
        obj.parent = arm
        mod = obj.modifiers.new(name="Armature", type="ARMATURE")
        mod.object = arm
        v_indices = [v.index for v in obj.data.vertices]
        for bname, weight in bone_weights:
            vg = obj.vertex_groups.new(name=bname)
            vg.add(v_indices, weight, "REPLACE")
        parts.append(obj)
        return obj

    # 1. Sculpted Armored Cuirass & Ribbed Under-Suit (spine.001 / spine.002 / spine.003)
    hips_p = b_head("DEF-hips")
    sp1 = b_mid("DEF-spine.001")
    sp2 = b_mid("DEF-spine.002")
    sp3 = b_mid("DEF-spine.003")
    neck_p = b_head("DEF-neck")
    head_p = b_mid("DEF-head", 0.45)

    # Pelvis & Tassets (DEF-hips)
    bm = bmesh.new()
    add_cyl(bm, hips_p + Vector((0, 0, -0.09)), sp1 + Vector((0, 0, 0.04)), 0.15, 0.165, 10)
    for s in [-1, 1]:
        add_box(bm, hips_p + Vector((s * 0.16, -0.03, -0.10)), (0.12, 0.20, 0.26), (0.10, s * 0.26, 0))
    add_box(bm, hips_p + Vector((0, -0.15, -0.16)), (0.15, 0.04, 0.34), (0.16, 0, 0))
    make_rigged_part("BossPelvis", bm, m_plate, [("DEF-hips", 1.0)])

    # Torso Breastplate & Layered Dorsal Spine Armor (DEF-spine.002 / DEF-spine.003)
    bm = bmesh.new()
    rings = []
    for lv, (z_p, rx, ry) in enumerate([
        (sp1.z, 0.155, 0.125),
        (sp2.z, 0.195, 0.148),
        (sp3.z, 0.245, 0.162),
        (neck_p.z - 0.01, 0.150, 0.122),
    ]):
        rings.append([(rx * math.cos(k * math.tau / 12), ry * math.sin(k * math.tau / 12) + sp2.y, z_p) for k in range(12)])
    loft_profile(bm, rings)
    # Sharp angled pectoral plates
    for s in [-1, 1]:
        add_box(bm, Vector((s * 0.11, sp3.y - 0.135, sp3.z - 0.02)), (0.16, 0.065, 0.18), (0.15, -s * 0.32, s * 0.18))
    # High gothic gorget collar
    add_cyl(bm, Vector((0, neck_p.y, neck_p.z - 0.02)), Vector((0, neck_p.y, neck_p.z + 0.085)), 0.135, 0.155, 10)
    make_rigged_part("BossCuirass", bm, m_plate, [("DEF-spine.002", 0.55), ("DEF-spine.003", 0.45)])

    # Gold Chest Trim & Radiant Eclipse Core Sigil on Breastplate!
    bm_g = bmesh.new()
    add_box(bm_g, Vector((0, sp3.y - 0.165, sp3.z - 0.02)), (0.14, 0.03, 0.22))
    add_cyl(bm_g, Vector((0, hips_p.y, hips_p.z + 0.04)), Vector((0, hips_p.y, hips_p.z + 0.085)), 0.172, 0.172, 12)
    make_rigged_part("BossChestGold", bm_g, m_gold, [("DEF-spine.002", 0.6), ("DEF-spine.003", 0.4)])

    bm_core = bmesh.new()
    bmesh.ops.create_icosphere(bm_core, subdivisions=1, radius=0.055, matrix=Matrix.Translation((0, sp3.y - 0.185, sp3.z - 0.01)) @ Matrix.Diagonal((0.75, 0.45, 1.55, 1.0)))
    make_rigged_part("BossChestCore", bm_core, m_glow, [("DEF-spine.003", 1.0)], smooth=True)

    # 2. Iconic Horned Eclipse Helm + Hooded Dark Fantasy Crown + Glowing Crimson Visor Eyes!
    bm_h = bmesh.new()
    bmesh.ops.create_icosphere(bm_h, subdivisions=2, radius=0.135, matrix=Matrix.Translation(head_p) @ Matrix.Diagonal((0.92, 1.08, 1.18, 1.0)))
    # Sharp gothic faceplate beak
    add_box(bm_h, head_p + Vector((0, -0.105, -0.02)), (0.155, 0.11, 0.19), (0.18, 0, 0))
    # Twin dramatic curved Eclipse Horns sweeping upward and backward
    for s in [-1, 1]:
        h0 = head_p + Vector((s * 0.10, -0.02, 0.08))
        h1 = h0 + Vector((s * 0.10, 0.06, 0.16))
        h2 = h1 + Vector((s * 0.04, 0.12, 0.22))
        add_cyl(bm_h, h0, h1, 0.036, 0.022, 7)
        add_cyl(bm_h, h1, h2, 0.022, 0.005, 6)
    make_rigged_part("BossHelm", bm_h, m_plate, [("DEF-head", 1.0)])

    bm_hg = bmesh.new()
    # Gold central crest fin & halo ring behind helm
    add_box(bm_hg, head_p + Vector((0, 0.0, 0.18)), (0.024, 0.24, 0.12))
    for i in range(18):
        a0 = i * math.tau / 18
        a1 = (i + 1) * math.tau / 18
        p0 = head_p + Vector((0.30 * math.cos(a0), 0.16, 0.10 + 0.30 * math.sin(a0)))
        p1 = head_p + Vector((0.30 * math.cos(a1), 0.16, 0.10 + 0.30 * math.sin(a1)))
        add_cyl(bm_hg, p0, p1, 0.011, 0.011, 6, False)
    make_rigged_part("BossCrown", bm_hg, m_gold, [("DEF-head", 1.0)])

    bm_eye = bmesh.new()
    for s in [-1, 1]:
        add_box(bm_eye, head_p + Vector((s * 0.042, -0.158, 0.008)), (0.048, 0.016, 0.016), (0, s * 0.22, -s * 0.18))
    make_rigged_part("BossVisorEyes", bm_eye, m_glow, [("DEF-head", 1.0)], smooth=True)

    # 3. Layered Spiked Pauldrons + Vambraces + Armored Gauntlets (Left & Right)
    for side, s in [("L", 1), ("R", -1)]:
        ua_h, ua_t = b_head(f"DEF-upper_arm.{side}"), b_tail(f"DEF-upper_arm.{side}")
        fa_h, fa_t = b_head(f"DEF-forearm.{side}"), b_tail(f"DEF-forearm.{side}")
        ha_h, ha_t = b_head(f"DEF-hand.{side}"), b_tail(f"DEF-hand.{side}")

        bm_ua = bmesh.new()
        add_cyl(bm_ua, ua_h, ua_t, 0.072, 0.056, 8)
        # Massive 2-tier spiked pauldron on shoulder!
        p_c = ua_h + Vector((s * 0.03, 0.0, 0.055))
        bmesh.ops.create_icosphere(bm_ua, subdivisions=2, radius=0.145, matrix=Matrix.Translation(p_c) @ Matrix.Diagonal((1.18, 1.05, 0.85, 1.0)))
        add_cyl(bm_ua, p_c + Vector((s * 0.05, 0, 0.05)), p_c + Vector((s * 0.22, 0.04, 0.16)), 0.042, 0.008, 6)
        make_rigged_part(f"BossUpperArm_{side}", bm_ua, m_plate, [(f"DEF-upper_arm.{side}", 1.0)])

        bm_fa = bmesh.new()
        add_cyl(bm_fa, fa_h, fa_t, 0.058, 0.048, 8)
        # Flared elbow guard & forearm blade fin
        add_box(bm_fa, fa_h.lerp(fa_t, 0.45) + Vector((0, 0.045, 0.02)), (0.045, 0.065, 0.18))
        make_rigged_part(f"BossForearm_{side}", bm_fa, m_steel, [(f"DEF-forearm.{side}", 1.0)])

        bm_ha = bmesh.new()
        add_box(bm_ha, ha_h.lerp(ha_t, 0.45), (0.078, 0.062, 0.105))
        make_rigged_part(f"BossHand_{side}", bm_ha, m_plate, [(f"DEF-hand.{side}", 1.0)])

    # 4. Armored Thighs + Flared Greaves + Armored Sabaton Boots (Left & Right)
    for side, s in [("L", 1), ("R", -1)]:
        th_h, th_t = b_head(f"DEF-thigh.{side}"), b_tail(f"DEF-thigh.{side}")
        sh_h, sh_t = b_head(f"DEF-shin.{side}"), b_tail(f"DEF-shin.{side}")
        ft_h, ft_t = b_head(f"DEF-foot.{side}"), b_tail(f"DEF-foot.{side}")

        bm_th = bmesh.new()
        add_cyl(bm_th, th_h, th_t, 0.098, 0.072, 10)
        make_rigged_part(f"BossThigh_{side}", bm_th, m_plate, [(f"DEF-thigh.{side}", 1.0)])

        bm_sh = bmesh.new()
        add_cyl(bm_sh, sh_h, sh_t, 0.076, 0.054, 10)
        # Pointed gothic knee cop
        add_box(bm_sh, sh_h + Vector((0, -0.075, 0.02)), (0.095, 0.065, 0.13), (0.24, 0, 0))
        make_rigged_part(f"BossGreave_{side}", bm_sh, m_steel, [(f"DEF-shin.{side}", 1.0)])

        bm_ft = bmesh.new()
        add_cyl(bm_ft, ft_h + Vector((0, 0.04, 0.02)), ft_t + Vector((0, -0.06, -0.01)), 0.066, 0.052, 8)
        make_rigged_part(f"BossBoot_{side}", bm_ft, m_plate, [(f"DEF-foot.{side}", 1.0)])

    # 5. Tattered Long Flowing Dark Fantasy Cloak weighted smoothly to cape_l/c/r_0..2 spring bones!
    bm_cape = bmesh.new()
    cols = 7
    rows = 10
    grid = []
    top_z = chest_tail.z - 0.02
    for r in range(rows):
        u = r / float(rows - 1)
        row_v = []
        z = top_z - u * 1.24
        y_back = chest_tail.y + 0.16 + u * 0.22
        half_w = 0.24 + u * 0.26
        for c in range(cols):
            v = (c / float(cols - 1)) * 2.0 - 1.0
            # Tattered jagged hem at bottom
            tatter = -0.14 * abs(math.sin(c * 2.3)) * (u ** 2.2)
            x = v * half_w
            y = y_back - 0.04 * (v * v) + 0.025 * math.sin(c * 1.8)
            row_v.append(bm_cape.verts.new((x, y, z + tatter)))
        grid.append(row_v)
    for r in range(rows - 1):
        for c in range(cols - 1):
            bm_cape.faces.new((grid[r][c], grid[r][c + 1], grid[r + 1][c + 1], grid[r + 1][c]))
    # Solidify slightly so cloak is crisp from both sides
    bmesh.ops.solidify(bm_cape, geom=bm_cape.faces[:] + bm_cape.edges[:] + bm_cape.verts[:], thickness=0.014)
    cape_obj = add_mesh_obj("BossTatteredCape", bm_cape, m_cloth, smooth=True)
    cape_obj.parent = arm
    cmod = cape_obj.modifiers.new(name="Armature", type="ARMATURE")
    cmod.object = arm
    for cname, _, _ in cape_specs:
        for seg in range(3):
            cape_obj.vertex_groups.new(name=f"{cname}_{seg}")
    cape_obj.vertex_groups.new(name="DEF-spine.003")
    for vert in cape_obj.data.vertices:
        u = max(0.0, min(1.0, (top_z - vert.co.z) / 1.28))
        if u < 0.08:
            cape_obj.vertex_groups["DEF-spine.003"].add([vert.index], 1.0, "REPLACE")
        else:
            chain = "cape_l" if vert.co.x < -0.11 else ("cape_r" if vert.co.x > 0.11 else "cape_c")
            seg = 0 if u < 0.38 else (1 if u < 0.72 else 2)
            cape_obj.vertex_groups[f"{chain}_{seg}"].add([vert.index], 1.0, "REPLACE")

    # Select all objects and export rigged Boss GLB!
    bpy.ops.object.select_all(action="SELECT")
    export_glb(os.path.join(BOSSES_DIR, "boss_default.glb"), export_skins=True)


if __name__ == "__main__":
    print("=== BUILDING 7 SCULPTED 3D WEAPONS ===")
    build_weapon_0_katana()
    build_weapon_1_twin_blades()
    build_weapon_2_greatsword()
    build_weapon_3_spear()
    build_weapon_4_scythe()
    build_weapon_5_staff()
    build_weapon_6_chakram()

    print("=== BUILDING 3 CINEMATIC 3D ARENA MAPS ===")
    build_map_0_eclipse_ruins()
    build_map_3_volcanic_crater()
    build_map_6_snow_lightning()

    print("=== BUILDING DARK FANTASY RIGGED BOSS ===")
    build_dark_fantasy_boss()
    print("=== WAVE 1 BLENDER ASSETS COMPLETE ===")
