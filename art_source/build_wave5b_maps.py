"""
Wave-5B (Direction O) — Remaining 4 Cinematic 3D Arena Maps (Blender 4.3.2)
Completes the full 7/7 sculpted 3D arena roster in custom_assets/maps/ (joining map_0, map_3, map_6):
  - map_1.glb : ĐỀN ANH ĐÀO HUYẾT NGUYỆT — Towering crimson Torii gates, lantern shrines, twisted sakura
                trees with glowing crimson-pink blossom canopies around outer perimeter (R > 26.5m)
  - map_2.glb : THÁP THIÊN VĂN GƯƠNG NƯỚC (Ref #5 inspired!) — Grand silver-sapphire observatory arches,
                floating crystalline mirror obelisks, concentric astronomical rings & glowing star pillars
  - map_4.glb : ĐÌNH LÁ PHONG BAN NGÀY (Reference Video inspired!) — Layered curved-eave Eastern temple
                pavilions, stone balustrades, scattered autumn crimson-maple trees along outer rim (R > 27m)
  - map_5.glb : TÀN TÍCH HÀNH TINH XANH NỨT ĐÔI (Ref #4 inspired!) — Massive weathered broken megalith
                columns, monumental North Boss archway, levitating turquoise planetary shards & rift core

All 4 maps preserve a crystal-clear R=25.5m center arena + low South camera side (+Z in Godot / -Y in Blender)
so camera views are never blocked! 100% original procedural 3D art.
"""
import bpy
import bmesh
import math
import os
import random
import hashlib
from mathutils import Euler, Matrix, Vector

MAPS_DIR = r"d:\GITHUB\EclipseAscension\custom_assets\maps"


def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    os.makedirs(MAPS_DIR, exist_ok=True)


def make_mat(name, base_rgba, metallic=0.12, roughness=0.55, emit_rgba=None, emit_strength=0.0):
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


def add_mesh_obj(name, bm, mat, smooth=False):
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


def add_sphere(bm, center, rad_xyz, segs=12, rings=8):
    m = Matrix.Translation(Vector(center)) @ Matrix.Diagonal((rad_xyz[0], rad_xyz[1], rad_xyz[2], 1.0))
    bmesh.ops.create_uvsphere(bm, u_segments=segs, v_segments=rings, radius=1.0, matrix=m)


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


# Helper: Blender +Y = Godot -Z (North Boss Gate), Blender -Y = Godot +Z (South Camera side -> keep open & low!)
def is_south_camera(ang):
    # Angle near -pi/2 (i.e. y < 0, South in Godot)
    return math.sin(ang) < -0.55


# ==============================================================================
# MAP 1: ĐỀN ANH ĐÀO HUYẾT NGUYỆT (Blood-Moon Sakura Torii Shrine)
# ==============================================================================
def build_map_1_sakura_shrine():
    reset_scene()
    rng = random.Random(101)
    m_red = make_mat("sak_vermilion", (0.48, 0.05, 0.08, 1.0), metallic=0.18, roughness=0.38)
    m_dark = make_mat("sak_obsidian", (0.09, 0.08, 0.12, 1.0), metallic=0.25, roughness=0.52)
    m_bark = make_mat("sak_bark", (0.14, 0.09, 0.08, 1.0), metallic=0.05, roughness=0.78)
    m_blossom = make_mat("sak_blossom", (0.92, 0.34, 0.56, 1.0), metallic=0.04, roughness=0.58, emit_rgba=(0.88, 0.22, 0.48, 1.0), emit_strength=0.65)
    m_lamp = make_mat("sak_lamp_glow", (1.0, 0.56, 0.28, 1.0), metallic=0.05, roughness=0.2, emit_rgba=(1.0, 0.45, 0.22, 1.0), emit_strength=4.5)

    bm_red, bm_dark, bm_bark, bm_blos, bm_lamp = bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new()

    # Monumental North Torii Boss Gate (Blender +Y = 26.8)
    for sx in (-6.4, 6.4):
        add_cyl(bm_red, (sx, 26.8, -0.5), (sx, 26.8, 13.8), 0.78, 0.62, 12)
        add_cyl(bm_dark, (sx, 26.8, -0.5), (sx, 26.8, 1.8), 1.08, 0.92, 10)
    add_box(bm_red, (0, 26.8, 11.2), (16.4, 0.95, 1.05))
    add_box(bm_red, (0, 26.8, 13.8), (19.2, 1.45, 1.15))
    add_box(bm_dark, (0, 26.8, 14.55), (20.4, 1.65, 0.55))
    add_box(bm_dark, (0, 26.8, 12.5), (1.3, 1.1, 2.2))
    add_box(bm_lamp, (0, 26.2, 12.5), (0.85, 0.25, 1.45))

    # Perimeter Stone Lanterns & Flanking Torii Shrines
    for i in range(14):
        ang = i * math.tau / 14.0
        if is_south_camera(ang) or abs(ang - math.pi * 0.5) < 0.32:
            continue
        r = 26.6
        x, y = r * math.cos(ang), r * math.sin(ang)
        if i % 2 == 0:
            # Stone Toro Lantern
            add_cyl(bm_dark, (x, y, -0.4), (x, y, 2.8), 0.65, 0.36, 8)
            add_box(bm_dark, (x, y, 3.85), (1.45, 1.45, 0.35), (0, 0, ang))
            add_box(bm_lamp, (x, y, 3.25), (0.72, 0.72, 0.82), (0, 0, ang))
            add_spike(bm_dark, (x, y, 4.02), (x, y, 4.95), 0.95, 4)
        else:
            # Gnarled Outer Sakura Tree (R = 28.5..31.0 -> spacious, never blocks arena!)
            rx, ry = (r + 2.4) * math.cos(ang), (r + 2.4) * math.sin(ang)
            top = Vector((rx - math.cos(ang) * 1.4, ry - math.sin(ang) * 1.4, rng.uniform(7.2, 9.6)))
            mid = Vector((rx, ry, 3.8))
            add_cyl(bm_bark, (rx, ry, -0.6), mid, 0.85, 0.58, 8)
            add_cyl(bm_bark, mid, top, 0.58, 0.32, 7)
            for b_k in range(4):
                ba = ang + (b_k - 1.5) * 0.75
                bt = top + Vector((math.cos(ba) * 3.2, math.sin(ba) * 3.2, rng.uniform(0.5, 2.2)))
                add_cyl(bm_bark, top, bt, 0.28, 0.12, 6)
                add_sphere(bm_blos, bt, (rng.uniform(2.6, 3.8), rng.uniform(2.4, 3.6), rng.uniform(1.5, 2.3)), 10, 7)

    # Low stone rim curb all around (including South)
    for i in range(28):
        a = i * math.tau / 28.0
        x, y = 25.6 * math.cos(a), 25.6 * math.sin(a)
        add_box(bm_dark, (x, y, 0.25), (4.2, 1.1, 0.65), (0, 0, a + math.pi * 0.5))

    add_mesh_obj("SakuraVermilion", bm_red, m_red)
    add_mesh_obj("SakuraStone", bm_dark, m_dark)
    add_mesh_obj("SakuraTrunks", bm_bark, m_bark)
    add_mesh_obj("SakuraBlossoms", bm_blos, m_blossom, smooth=True)
    add_mesh_obj("SakuraLanterns", bm_lamp, m_lamp)
    export_map(os.path.join(MAPS_DIR, "map_1.glb"))


# ==============================================================================
# MAP 2: THÁP THIÊN VĂN GƯƠNG NƯỚC (Ref #5 Astral Mirror Observatory)
# ==============================================================================
def build_map_2_astral_mirror():
    reset_scene()
    m_marble = make_mat("mir_marble", (0.12, 0.19, 0.34, 1.0), metallic=0.45, roughness=0.22)
    m_gold = make_mat("mir_gold", (0.88, 0.74, 0.36, 1.0), metallic=0.88, roughness=0.20)
    m_glass = make_mat("mir_crystal", (0.45, 0.85, 1.0, 1.0), metallic=0.85, roughness=0.08, emit_rgba=(0.24, 0.74, 1.0, 1.0), emit_strength=2.2)

    bm_m, bm_g, bm_c = bmesh.new(), bmesh.new(), bmesh.new()

    # North Grand Astral Mirror Portal & Giant Celestial Astrolabe Rings
    for sx in (-6.0, 6.0):
        add_cyl(bm_m, (sx, 26.5, -0.5), (sx, 26.5, 14.5), 1.15, 0.85, 10)
        add_spike(bm_c, (sx, 26.5, 14.5), (sx, 26.5, 18.2), 0.75, 6)
    for i in range(32):
        a0, a1 = i * math.tau / 32, (i + 1) * math.tau / 32
        p0 = Vector((9.5 * math.cos(a0), 27.5, 11.5 + 9.5 * math.sin(a0)))
        p1 = Vector((9.5 * math.cos(a1), 27.5, 11.5 + 9.5 * math.sin(a1)))
        add_cyl(bm_g, p0, p1, 0.34, 0.34, 8)
        q0 = Vector((12.4 * math.cos(a0), 28.2 + 2.2 * math.sin(a0), 12.2 + 12.4 * math.sin(a0)))
        q1 = Vector((12.4 * math.cos(a1), 28.2 + 2.2 * math.sin(a1), 12.2 + 12.4 * math.sin(a1)))
        add_cyl(bm_c, q0, q1, 0.20, 0.20, 6)

    # 12 Tall Reflecting Mirror Monolith Columns + Floating Prism Diamonds
    for i in range(12):
        ang = i * math.tau / 12.0
        if is_south_camera(ang) or abs(ang - math.pi * 0.5) < 0.30:
            continue
        r = 26.8
        x, y = r * math.cos(ang), r * math.sin(ang)
        h = 11.5 if i % 2 == 0 else 8.2
        add_cyl(bm_m, (x, y, -0.5), (x, y, h), 1.05, 0.72, 8)
        add_box(bm_c, (x - math.cos(ang) * 0.6, y - math.sin(ang) * 0.6, h * 0.55), (0.35, 1.55, h * 0.65), (0, 0, ang))
        add_cyl(bm_g, (x, y, h), (x, y, h + 0.5), 1.15, 1.15, 8)
        # Floating diamond crystal above each pillar
        add_spike(bm_c, (x, y, h + 2.4), (x, y, h + 4.4), 0.78, 4)
        add_spike(bm_c, (x, y, h + 2.4), (x, y, h + 0.9), 0.78, 4)

    add_mesh_obj("MirrorMarble", bm_m, m_marble)
    add_mesh_obj("MirrorGold", bm_g, m_gold)
    add_mesh_obj("MirrorCrystals", bm_c, m_glass)
    export_map(os.path.join(MAPS_DIR, "map_2.glb"))


# ==============================================================================
# MAP 4: ĐÌNH LÁ PHONG BAN NGÀY (Reference Video Scarlet-Maple Courtyard)
# ==============================================================================
def build_map_4_maple_courtyard():
    reset_scene()
    rng = random.Random(404)
    m_stone = make_mat("map4_stone", (0.36, 0.34, 0.32, 1.0), metallic=0.08, roughness=0.68)
    m_wood = make_mat("map4_timber", (0.28, 0.11, 0.08, 1.0), metallic=0.10, roughness=0.58)
    m_roof = make_mat("map4_tile", (0.14, 0.16, 0.22, 1.0), metallic=0.28, roughness=0.42)
    m_maple = make_mat("map4_maple_leaf", (0.86, 0.16, 0.12, 1.0), metallic=0.02, roughness=0.62, emit_rgba=(0.75, 0.14, 0.08, 1.0), emit_strength=0.35)
    m_gold = make_mat("map4_gold", (0.90, 0.68, 0.24, 1.0), metallic=0.82, roughness=0.26)

    bm_st, bm_wd, bm_rf, bm_mp, bm_gd = bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new(), bmesh.new()

    # North Grand Multi-Tiered Pavilion Boss Hall (Blender +Y = 27.5)
    add_box(bm_st, (0, 28.5, 0.8), (18.0, 6.5, 2.2))
    for sx in (-6.8, -3.4, 3.4, 6.8):
        add_cyl(bm_wd, (sx, 26.5, 1.8), (sx, 26.5, 9.2), 0.55, 0.48, 10)
    # Tier 1 & Tier 2 Sweeping Curved Roofs
    add_box(bm_rf, (0, 28.5, 9.8), (21.5, 9.0, 1.1))
    add_box(bm_rf, (0, 28.5, 11.4), (17.5, 7.2, 1.2))
    add_box(bm_rf, (0, 28.5, 13.8), (13.0, 5.4, 1.4))
    add_box(bm_gd, (0, 28.5, 14.9), (13.8, 0.65, 0.55))

    # Spacious Perimeter Stone Balustrades & Autumn Maple Trees (R >= 27.5m -> unobstructed!)
    for i in range(16):
        ang = i * math.tau / 16.0
        if abs(ang - math.pi * 0.5) < 0.36:
            continue
        x, y = 26.0 * math.cos(ang), 26.0 * math.sin(ang)
        add_box(bm_st, (x, y, 0.65), (5.2, 0.65, 1.2), (0, 0, ang + math.pi * 0.5))
        add_cyl(bm_st, (x, y, 0.0), (x, y, 1.75), 0.42, 0.38, 8)
        if not is_south_camera(ang) and i % 2 == 1:
            tx, ty = 29.8 * math.cos(ang), 29.8 * math.sin(ang)
            top = Vector((tx, ty, rng.uniform(7.5, 10.5)))
            add_cyl(bm_wd, (tx, ty, -0.5), top, 0.85, 0.38, 8)
            for k in range(4):
                ba = ang + (k - 1.5) * 0.8
                br = top + Vector((math.cos(ba) * 3.4, math.sin(ba) * 3.4, rng.uniform(0.4, 2.0)))
                add_cyl(bm_wd, top, br, 0.26, 0.10, 6)
                add_sphere(bm_mp, br, (rng.uniform(2.6, 3.9), rng.uniform(2.4, 3.6), rng.uniform(1.4, 2.2)), 10, 7)

    add_mesh_obj("CourtyardStone", bm_st, m_stone)
    add_mesh_obj("CourtyardTimber", bm_wd, m_wood)
    add_mesh_obj("CourtyardRoofs", bm_rf, m_roof)
    add_mesh_obj("ScarletMaples", bm_mp, m_maple, smooth=True)
    add_mesh_obj("CourtyardGold", bm_gd, m_gold)
    export_map(os.path.join(MAPS_DIR, "map_4.glb"))


# ==============================================================================
# MAP 5: TÀN TÍCH HÀNH TINH XANH NỨT ĐÔI (Ref #4 Bleak Faith Megalith Ruins)
# ==============================================================================
def build_map_5_split_planet():
    reset_scene()
    rng = random.Random(505)
    m_ruin = make_mat("ref4_megalith", (0.13, 0.16, 0.21, 1.0), metallic=0.18, roughness=0.72)
    m_dark = make_mat("ref4_basalt", (0.06, 0.08, 0.12, 1.0), metallic=0.22, roughness=0.64)
    m_teal = make_mat("ref4_teal_core", (0.18, 0.92, 1.0, 1.0), metallic=0.15, roughness=0.16, emit_rgba=(0.14, 0.88, 1.0, 1.0), emit_strength=4.8)

    bm_r, bm_d, bm_t = bmesh.new(), bmesh.new(), bmesh.new()

    # Monumental North Broken Portal Framing the Colossal Split Blue Planet (Ref #4!)
    for sx in (-6.8, 6.8):
        add_cyl(bm_r, (sx, 26.8, -0.5), (sx, 26.8, 15.5), 1.55, 1.25, 12)
        add_box(bm_r, (sx, 26.8, 15.8), (3.4, 3.4, 1.2))
    add_box(bm_r, (-3.6, 26.8, 16.6), (7.2, 2.2, 1.6), (0, 0.14, 0))
    add_box(bm_r, (4.2, 26.8, 16.2), (6.0, 2.2, 1.5), (0, -0.18, 0))
    # Levitating glowing turquoise rift shards between portal towers!
    for k in range(7):
        sx = (k - 3) * 1.45
        sz = 8.5 + 2.2 * math.sin(k * 1.3)
        add_spike(bm_t, (sx, 28.2, sz - 1.2), (sx + 0.3, 28.2, sz + 1.8), 0.55, 5)
        add_box(bm_d, (sx * 1.6, 30.5, sz + 2.6), (1.8, 1.4, 2.2), (k * 0.4, k * 0.7, 0.3))

    # Ring of Towering Weathered Ruined Stone Columns + Shattered Lintels (Ref #4!)
    for i in range(12):
        ang = i * math.tau / 12.0
        if is_south_camera(ang) or abs(ang - math.pi * 0.5) < 0.34:
            continue
        r = 26.8
        x, y = r * math.cos(ang), r * math.sin(ang)
        h = rng.uniform(7.5, 16.2)
        add_cyl(bm_r, (x, y, -0.6), (x, y, h), 1.35, 1.12, 10)
        add_box(bm_d, (x, y, 0.4), (3.2, 3.2, 1.2), (0, 0, ang))
        if i % 3 == 0:
            # Levitating split planetary boulder & turquoise rift crystal!
            fx, fy = (r + 3.2) * math.cos(ang), (r + 3.2) * math.sin(ang)
            add_box(bm_d, (fx, fy, h + 3.5), (2.4, 2.0, 2.8), (0.3, 0.5, ang))
            add_spike(bm_t, (fx, fy, h + 1.2), (fx, fy, h + 5.8), 0.65, 5)

    add_mesh_obj("SplitPlanetColumns", bm_r, m_ruin)
    add_mesh_obj("SplitPlanetBasalt", bm_d, m_dark)
    add_mesh_obj("SplitPlanetRiftCore", bm_t, m_teal)
    export_map(os.path.join(MAPS_DIR, "map_5.glb"))


if __name__ == "__main__":
    build_map_1_sakura_shrine()
    build_map_2_astral_mirror()
    build_map_4_maple_courtyard()
    build_map_5_split_planet()
    print("WAVE5B_MAPS_DONE")
