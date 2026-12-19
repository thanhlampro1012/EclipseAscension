"""Bake Wave 11 3D VFX Flipbooks & Single-Frame Arcs using Blender 4.3.2.

Outputs 5 high-contrast RGBA 1024x1024 PNGs under game/assets/vfx/:
  - fx_fire_flipbook.png       (4x4 volumetric swirling flame/smoke plume; R=core, G=mid, B=smoke, A=density)
  - fx_lightning_flipbook.png  (4x4 3D fractal branched lightning arcs; R=white core, G=plasma halo, A=coverage)
  - fx_frost_mist_flipbook.png (4x4 volumetric swirling cold mist & ice dust; R=crystal sparkle, G=frost, B=mist, A=density)
  - fx_slash_arc.png           (1024x1024 calligraphic tapered anime crescent slash with speed streaks)
  - fx_smoke_ring.png          (1024x1024 billowing 3D expanding shockwave dust/smoke ring)

Run with:
  blender.exe --background --python art_source/build_wave11_vfx_sheets.py
"""

from __future__ import annotations

import hashlib
import math
import os
import random
import shutil
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector

ROOT = Path(__file__).resolve().parent.parent
VFX_DIR = ROOT / "game" / "assets" / "vfx"
TEMP_DIR = ROOT / "_temp" / "vfx_bake"

SHEET_SIZE = 1024
CELL_SIZE = 256
GRID = 4


def clear_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def setup_render(res: int, samples: int = 16, transparent: bool = True) -> bpy.types.Scene:
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = samples
    scene.cycles.use_adaptive_sampling = True
    scene.cycles.use_denoising = False
    scene.cycles.max_bounces = 2
    scene.cycles.diffuse_bounces = 0
    scene.cycles.glossy_bounces = 0
    scene.cycles.transmission_bounces = 0
    scene.cycles.volume_bounces = 0
    scene.cycles.transparent_max_bounces = 8
    scene.cycles.volume_step_rate = 1.6
    scene.cycles.volume_max_steps = 48

    scene.render.resolution_x = res
    scene.render.resolution_y = res
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.image_settings.color_depth = "8"
    scene.render.film_transparent = transparent
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.view_settings.exposure = 0.0
    scene.view_settings.gamma = 1.0

    world = bpy.data.worlds.new("VFXWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.0, 0.0, 0.0, 1.0)
        bg.inputs[1].default_value = 0.0
    return scene


def add_ortho_cam(scene: bpy.types.Scene, ortho_scale: float = 2.6, loc=(0.0, -4.0, 0.0), rot=(math.pi / 2.0, 0.0, 0.0)) -> bpy.types.Object:
    cam_data = bpy.data.cameras.new("OrthoCam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = ortho_scale
    cam_data.clip_start = 0.1
    cam_data.clip_end = 25.0
    cam_obj = bpy.data.objects.new("OrthoCam", cam_data)
    scene.collection.objects.link(cam_obj)
    cam_obj.location = loc
    cam_obj.rotation_euler = rot
    scene.camera = cam_obj
    return cam_obj


def load_rgba(path: Path) -> np.ndarray:
    img = bpy.data.images.load(str(path), check_existing=False)
    w, h = img.size[0], img.size[1]
    arr = np.array(img.pixels[:], dtype=np.float32).reshape((h, w, 4))
    bpy.data.images.remove(img)
    return arr


def save_rgba(arr: np.ndarray, out_path: Path) -> None:
    arr = np.clip(arr, 0.0, 1.0).astype(np.float32)
    h, w, _ = arr.shape
    img = bpy.data.images.new(out_path.stem, width=w, height=h, alpha=True)
    img.pixels.foreach_set(arr.ravel())
    img.filepath_raw = str(out_path)
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def compose_sheet(frames: list[np.ndarray], out_path: Path) -> None:
    # Blender image pixel arrays are bottom-to-top; Godot samples UV (0,0) at top-left!
    sheet = np.zeros((SHEET_SIZE, SHEET_SIZE, 4), dtype=np.float32)
    for idx, frame in enumerate(frames):
        cx = idx % GRID
        cy = idx // GRID
        # Place row 0 at top of PNG (highest Y in Blender buffer)
        y0 = (GRID - 1 - cy) * CELL_SIZE
        x0 = cx * CELL_SIZE
        sheet[y0 : y0 + CELL_SIZE, x0 : x0 + CELL_SIZE, :] = frame
    save_rgba(sheet, out_path)


def radial_edge_mask(size: int, inner: float = 0.62, outer: float = 0.94) -> np.ndarray:
    y, x = np.mgrid[0:size, 0:size].astype(np.float32)
    u = (x + 0.5) / size * 2.0 - 1.0
    v = (y + 0.5) / size * 2.0 - 1.0
    r = np.sqrt(u * u + v * v)
    t = np.clip((r - inner) / max(1e-4, outer - inner), 0.0, 1.0)
    return 1.0 - (t * t * (3.0 - 2.0 * t))


def soft_box_blur(img: np.ndarray, radius: int) -> np.ndarray:
    out = img.copy()
    for _ in range(2):
        # Horizontal pass
        acc = np.zeros_like(out)
        for d in range(-radius, radius + 1):
            acc += np.roll(out, d, axis=1)
        out = acc / float(2 * radius + 1)
        # Vertical pass
        acc = np.zeros_like(out)
        for d in range(-radius, radius + 1):
            acc += np.roll(out, d, axis=0)
        out = acc / float(2 * radius + 1)
    return out


def bake_volumetric_fire_sheet(out_path: Path) -> None:
    """Render 4x4 volumetric swirling fire & dark smoke plume in Cycles CPU."""
    clear_scene()
    scene = setup_render(CELL_SIZE, samples=12, transparent=True)
    add_ortho_cam(scene, ortho_scale=2.55, loc=(0.0, -4.0, 0.0))

    # Build a centered sphere mesh carrying a 4D turbulent Principled Volume shader
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=1.18, location=(0.0, 0.0, 0.0))
    dom = bpy.context.active_object
    mat = bpy.data.materials.new("VolFireMat")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emit = nt.nodes.new("ShaderNodeEmission")
    vol_abs = nt.nodes.new("ShaderNodeVolumeAbsorption")
    add_sh = nt.nodes.new("ShaderNodeAddShader")
    nt.links.new(emit.outputs[0], add_sh.inputs[0])
    nt.links.new(vol_abs.outputs[0], add_sh.inputs[1])
    nt.links.new(add_sh.outputs[0], out.inputs["Volume"])

    # Object coordinates -> swirl warp -> 4D FBM Noise
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["Object"], sep.inputs["Vector"])

    # Vertical rise offset driven by frame progress
    mapping = nt.nodes.new("ShaderNodeMapping")
    nt.links.new(tc.outputs["Object"], mapping.inputs["Vector"])

    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.noise_dimensions = "4D"
    noise.inputs["Scale"].default_value = 3.2
    noise.inputs["Detail"].default_value = 7.0
    noise.inputs["Roughness"].default_value = 0.62
    noise.inputs["Distortion"].default_value = 1.45
    nt.links.new(mapping.outputs["Vector"], noise.inputs["Vector"])

    noise_hi = nt.nodes.new("ShaderNodeTexNoise")
    noise_hi.noise_dimensions = "4D"
    noise_hi.inputs["Scale"].default_value = 6.8
    noise_hi.inputs["Detail"].default_value = 5.0
    noise_hi.inputs["Roughness"].default_value = 0.58
    nt.links.new(mapping.outputs["Vector"], noise_hi.inputs["Vector"])

    # Distance from center for clean spherical falloff inside each cell
    vec_len = nt.nodes.new("ShaderNodeVectorMath")
    vec_len.operation = "LENGTH"
    nt.links.new(tc.outputs["Object"], vec_len.inputs[0])

    # Falloff = 1 - length / radius
    falloff = nt.nodes.new("ShaderNodeMapRange")
    falloff.clamp = True
    falloff.inputs["From Min"].default_value = 0.15
    falloff.inputs["From Max"].default_value = 1.02
    falloff.inputs["To Min"].default_value = 1.0
    falloff.inputs["To Max"].default_value = 0.0
    nt.links.new(vec_len.outputs["Value"], falloff.inputs["Value"])

    # Combine noise & falloff into raw density
    mix_n = nt.nodes.new("ShaderNodeMix")
    mix_n.data_type = "FLOAT"
    mix_n.inputs["Factor"].default_value = 0.35
    nt.links.new(noise.outputs["Fac"], mix_n.inputs[2])
    nt.links.new(noise_hi.outputs["Fac"], mix_n.inputs[3])

    mult_d = nt.nodes.new("ShaderNodeMath")
    mult_d.operation = "MULTIPLY"
    nt.links.new(mix_n.outputs[0], mult_d.inputs[0])
    nt.links.new(falloff.outputs["Result"], mult_d.inputs[1])

    # Density ramp -> encode R=hot core, G=mid flame, B=smoke
    ramp_r = nt.nodes.new("ShaderNodeValToRGB")
    ramp_r.color_ramp.elements[0].position = 0.22
    ramp_r.color_ramp.elements[0].color = (0.0, 0.0, 0.0, 1.0)
    ramp_r.color_ramp.elements[1].position = 0.44
    ramp_r.color_ramp.elements[1].color = (1.0, 0.0, 0.0, 1.0)
    nt.links.new(mult_d.outputs["Value"], ramp_r.inputs["Fac"])

    ramp_g = nt.nodes.new("ShaderNodeValToRGB")
    ramp_g.color_ramp.elements[0].position = 0.14
    ramp_g.color_ramp.elements[0].color = (0.0, 0.0, 0.0, 1.0)
    ramp_g.color_ramp.elements[1].position = 0.36
    ramp_g.color_ramp.elements[1].color = (0.0, 1.0, 0.0, 1.0)
    nt.links.new(mult_d.outputs["Value"], ramp_g.inputs["Fac"])

    ramp_b = nt.nodes.new("ShaderNodeValToRGB")
    ramp_b.color_ramp.elements[0].position = 0.08
    ramp_b.color_ramp.elements[0].color = (0.0, 0.0, 0.0, 1.0)
    ramp_b.color_ramp.elements[1].position = 0.28
    ramp_b.color_ramp.elements[1].color = (0.0, 0.0, 1.0, 1.0)
    nt.links.new(mult_d.outputs["Value"], ramp_b.inputs["Fac"])

    add_rg = nt.nodes.new("ShaderNodeMix")
    add_rg.data_type = "RGBA"
    add_rg.blend_type = "ADD"
    add_rg.inputs["Factor"].default_value = 1.0
    nt.links.new(ramp_r.outputs["Color"], add_rg.inputs[6])
    nt.links.new(ramp_g.outputs["Color"], add_rg.inputs[7])

    add_rgb = nt.nodes.new("ShaderNodeMix")
    add_rgb.data_type = "RGBA"
    add_rgb.blend_type = "ADD"
    add_rgb.inputs["Factor"].default_value = 1.0
    nt.links.new(add_rg.outputs[2], add_rgb.inputs[6])
    nt.links.new(ramp_b.outputs["Color"], add_rgb.inputs[7])

    nt.links.new(add_rgb.outputs[2], emit.inputs["Color"])

    em_str = nt.nodes.new("ShaderNodeMapRange")
    em_str.clamp = True
    em_str.inputs["From Min"].default_value = 0.18
    em_str.inputs["From Max"].default_value = 0.62
    em_str.inputs["To Min"].default_value = 0.0
    em_str.inputs["To Max"].default_value = 3.2
    nt.links.new(mult_d.outputs["Value"], em_str.inputs["Value"])
    nt.links.new(em_str.outputs["Result"], emit.inputs["Strength"])

    dens_str = nt.nodes.new("ShaderNodeMapRange")
    dens_str.clamp = True
    dens_str.inputs["From Min"].default_value = 0.16
    dens_str.inputs["From Max"].default_value = 0.50
    dens_str.inputs["To Min"].default_value = 0.0
    dens_str.inputs["To Max"].default_value = 7.5
    nt.links.new(mult_d.outputs["Value"], dens_str.inputs["Value"])
    nt.links.new(dens_str.outputs["Result"], vol_abs.inputs["Density"])
    vol_abs.inputs["Color"].default_value = (0.04, 0.04, 0.05, 1.0)

    dom.data.materials.append(mat)
    edge_mask = radial_edge_mask(CELL_SIZE, 0.58, 0.94)
    frames: list[np.ndarray] = []

    for fi in range(GRID * GRID):
        u = fi / float(GRID * GRID - 1)
        # Smooth organic rise + expansion + wispy dissipation
        rise = -0.30 + u * 1.35
        sc = 0.78 + 0.34 * math.sin(min(1.0, u * 1.25) * math.pi * 0.58)
        dom.scale = (sc * 0.96, sc * 0.96, sc * (1.02 + 0.22 * u))
        mapping.inputs["Location"].default_value = (0.0, 0.0, -rise)
        mapping.inputs["Rotation"].default_value = (0.0, 0.0, u * 2.4)
        noise.inputs["W"].default_value = 1.2 + u * 2.8
        noise_hi.inputs["W"].default_value = 3.5 + u * 4.0
        # Vibrant incandescent fire core across frames 0..11, transitioning into billowing dark smoke 11..15!
        ramp_r.color_ramp.elements[0].position = 0.16 + 0.34 * (u ** 1.3)
        ramp_r.color_ramp.elements[1].position = 0.34 + 0.38 * (u ** 1.3)
        ramp_g.color_ramp.elements[0].position = 0.10 + 0.22 * (u ** 1.2)
        ramp_g.color_ramp.elements[1].position = 0.28 + 0.26 * (u ** 1.2)
        em_str.inputs["To Max"].default_value = 5.6 * (1.0 - 0.32 * u)

        fp = TEMP_DIR / f"fire_{fi:02d}.png"
        scene.render.filepath = str(fp)
        bpy.ops.render.render(write_still=True)
        arr = load_rgba(fp)
        # Reconstruct crisp alpha from luminance + absorption so vfx_flipbook shader has rich ramp
        lum = np.maximum(np.maximum(arr[:, :, 0], arr[:, :, 1]), arr[:, :, 2])
        a_out = np.clip(np.maximum(arr[:, :, 3], lum * 1.25) * edge_mask * (1.0 - 0.28 * (u ** 2)), 0.0, 1.0)
        # Normalize RGB channels so hot core stays strong in R and mid flame in G
        r_ch = np.clip(arr[:, :, 0] * (1.25 - 0.35 * u), 0.0, 1.0)
        g_ch = np.clip(np.maximum(arr[:, :, 1], r_ch * 0.65) * 1.15, 0.0, 1.0)
        b_ch = np.clip(np.maximum(arr[:, :, 2], a_out * 0.42), 0.0, 1.0)
        frames.append(np.stack([r_ch, g_ch, b_ch, a_out], axis=-1))

    compose_sheet(frames, out_path)
    print(f"BAKED {out_path.name}")


def bake_volumetric_frost_mist_sheet(out_path: Path) -> None:
    """Render 4x4 billowing volumetric cold frost mist & crystal sparkles."""
    clear_scene()
    scene = setup_render(CELL_SIZE, samples=10, transparent=True)
    add_ortho_cam(scene, ortho_scale=2.55, loc=(0.0, -4.0, 0.0))

    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=1.18, location=(0.0, 0.0, 0.0))
    dom = bpy.context.active_object
    mat = bpy.data.materials.new("VolFrostMat")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emit = nt.nodes.new("ShaderNodeEmission")
    vol_abs = nt.nodes.new("ShaderNodeVolumeAbsorption")
    add_sh = nt.nodes.new("ShaderNodeAddShader")
    nt.links.new(emit.outputs[0], add_sh.inputs[0])
    nt.links.new(vol_abs.outputs[0], add_sh.inputs[1])
    nt.links.new(add_sh.outputs[0], out.inputs["Volume"])

    tc = nt.nodes.new("ShaderNodeTexCoord")
    mapping = nt.nodes.new("ShaderNodeMapping")
    nt.links.new(tc.outputs["Object"], mapping.inputs["Vector"])

    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.noise_dimensions = "4D"
    noise.inputs["Scale"].default_value = 2.6
    noise.inputs["Detail"].default_value = 6.0
    noise.inputs["Roughness"].default_value = 0.56
    noise.inputs["Distortion"].default_value = 0.85
    nt.links.new(mapping.outputs["Vector"], noise.inputs["Vector"])

    vor = nt.nodes.new("ShaderNodeTexVoronoi")
    vor.voronoi_dimensions = "4D"
    vor.inputs["Scale"].default_value = 11.5
    nt.links.new(mapping.outputs["Vector"], vor.inputs["Vector"])

    spark_ramp = nt.nodes.new("ShaderNodeValToRGB")
    spark_ramp.color_ramp.elements[0].position = 0.0
    spark_ramp.color_ramp.elements[0].color = (1.0, 1.0, 1.0, 1.0)
    spark_ramp.color_ramp.elements[1].position = 0.14
    spark_ramp.color_ramp.elements[1].color = (0.0, 0.0, 0.0, 1.0)
    nt.links.new(vor.outputs["Distance"], spark_ramp.inputs["Fac"])

    vec_len = nt.nodes.new("ShaderNodeVectorMath")
    vec_len.operation = "LENGTH"
    nt.links.new(tc.outputs["Object"], vec_len.inputs[0])

    falloff = nt.nodes.new("ShaderNodeMapRange")
    falloff.clamp = True
    falloff.inputs["From Min"].default_value = 0.12
    falloff.inputs["From Max"].default_value = 1.0
    falloff.inputs["To Min"].default_value = 1.0
    falloff.inputs["To Max"].default_value = 0.0
    nt.links.new(vec_len.outputs["Value"], falloff.inputs["Value"])

    mult_d = nt.nodes.new("ShaderNodeMath")
    mult_d.operation = "MULTIPLY"
    nt.links.new(noise.outputs["Fac"], mult_d.inputs[0])
    nt.links.new(falloff.outputs["Result"], mult_d.inputs[1])

    ramp_g = nt.nodes.new("ShaderNodeValToRGB")
    ramp_g.color_ramp.elements[0].position = 0.22
    ramp_g.color_ramp.elements[0].color = (0.0, 0.0, 0.0, 1.0)
    ramp_g.color_ramp.elements[1].position = 0.56
    ramp_g.color_ramp.elements[1].color = (0.0, 1.0, 0.45, 1.0)
    nt.links.new(mult_d.outputs["Value"], ramp_g.inputs["Fac"])

    mix_c = nt.nodes.new("ShaderNodeMix")
    mix_c.data_type = "RGBA"
    mix_c.blend_type = "ADD"
    mix_c.inputs["Factor"].default_value = 0.9
    nt.links.new(ramp_g.outputs["Color"], mix_c.inputs[6])
    nt.links.new(spark_ramp.outputs["Color"], mix_c.inputs[7])
    nt.links.new(mix_c.outputs[2], emit.inputs["Color"])

    em_str = nt.nodes.new("ShaderNodeMapRange")
    em_str.clamp = True
    em_str.inputs["From Min"].default_value = 0.14
    em_str.inputs["From Max"].default_value = 0.62
    em_str.inputs["To Min"].default_value = 0.0
    em_str.inputs["To Max"].default_value = 2.6
    nt.links.new(mult_d.outputs["Value"], em_str.inputs["Value"])
    nt.links.new(em_str.outputs["Result"], emit.inputs["Strength"])

    dens_str = nt.nodes.new("ShaderNodeMapRange")
    dens_str.clamp = True
    dens_str.inputs["From Min"].default_value = 0.15
    dens_str.inputs["From Max"].default_value = 0.55
    dens_str.inputs["To Min"].default_value = 0.0
    dens_str.inputs["To Max"].default_value = 3.2
    nt.links.new(mult_d.outputs["Value"], dens_str.inputs["Value"])
    nt.links.new(dens_str.outputs["Result"], vol_abs.inputs["Density"])
    vol_abs.inputs["Color"].default_value = (0.28, 0.52, 0.72, 1.0)

    dom.data.materials.append(mat)
    edge_mask = radial_edge_mask(CELL_SIZE, 0.56, 0.95)
    frames: list[np.ndarray] = []

    for fi in range(GRID * GRID):
        u = fi / float(GRID * GRID - 1)
        sc = 0.60 + 0.54 * (u ** 0.65)
        dom.scale = (sc * 1.08, sc, sc * 0.78)
        mapping.inputs["Location"].default_value = (u * 0.35, 0.0, -u * 0.45)
        mapping.inputs["Rotation"].default_value = (0.0, u * 0.9, u * 2.4)
        noise.inputs["W"].default_value = 0.5 + u * 2.0
        vor.inputs["W"].default_value = 1.0 + u * 1.4
        em_str.inputs["To Max"].default_value = 2.8 * (1.0 - 0.35 * u)

        fp = TEMP_DIR / f"frost_{fi:02d}.png"
        scene.render.filepath = str(fp)
        bpy.ops.render.render(write_still=True)
        arr = load_rgba(fp)
        lum = np.maximum(np.maximum(arr[:, :, 0], arr[:, :, 1]), arr[:, :, 2])
        fade_out = 1.0 - 0.35 * (u ** 2.2)
        a_out = np.clip(np.maximum(arr[:, :, 3], lum * 1.15) * edge_mask * fade_out, 0.0, 1.0)
        r_ch = np.clip(arr[:, :, 0] * 1.2, 0.0, 1.0)
        g_ch = np.clip(arr[:, :, 1] * 1.25, 0.0, 1.0)
        b_ch = np.clip(np.maximum(arr[:, :, 2], a_out * 0.55), 0.0, 1.0)
        frames.append(np.stack([r_ch, g_ch, b_ch, a_out], axis=-1))

    compose_sheet(frames, out_path)
    print(f"BAKED {out_path.name}")


def _make_curve_bolt(name: str, pts: list[Vector], radius: float, mat: bpy.types.Material, col: bpy.types.Collection) -> bpy.types.Object:
    cdata = bpy.data.curves.new(name, type="CURVE")
    cdata.dimensions = "3D"
    cdata.bevel_depth = radius
    cdata.bevel_resolution = 1
    spl = cdata.splines.new("POLY")
    spl.points.add(len(pts) - 1)
    for idx, pt in enumerate(pts):
        spl.points[idx].co = (pt.x, pt.y, pt.z, 1.0)
        t = idx / max(1, len(pts) - 1)
        spl.points[idx].radius = max(0.18, 1.0 - 0.72 * t)
    obj = bpy.data.objects.new(name, cdata)
    obj.data.materials.append(mat)
    col.objects.link(obj)
    return obj


def _subdivide_bolt(p0: Vector, p1: Vector, jag: float, rng: random.Random, depth: int = 4) -> list[Vector]:
    pts = [p0, p1]
    for d in range(depth):
        new_pts = [pts[0]]
        amp = jag * (0.56 ** d)
        for i in range(len(pts) - 1):
            a, b = pts[i], pts[i + 1]
            mid = (a + b) * 0.5
            mid.x += rng.uniform(-amp, amp)
            mid.y += rng.uniform(-amp * 0.4, amp * 0.4)
            mid.z += rng.uniform(-amp * 0.4, amp * 0.4)
            new_pts.append(mid)
            new_pts.append(b)
        pts = new_pts
    return pts


def bake_lightning_sheet(out_path: Path) -> None:
    """Render 4x4 3D fractal branched lightning arcs in Cycles CPU."""
    clear_scene()
    scene = setup_render(CELL_SIZE, samples=8, transparent=True)
    add_ortho_cam(scene, ortho_scale=2.4, loc=(0.0, -4.0, 0.0))

    mat_core = bpy.data.materials.new("BoltCore")
    mat_core.use_nodes = True
    em_c = mat_core.node_tree.nodes.get("Principled BSDF")
    if em_c:
        em_c.inputs["Base Color"].default_value = (1.0, 1.0, 0.0, 1.0)
        em_c.inputs["Emission Color"].default_value = (1.0, 0.96, 0.25, 1.0)
        em_c.inputs["Emission Strength"].default_value = 6.0

    mat_halo = bpy.data.materials.new("BoltHalo")
    mat_halo.use_nodes = True
    em_h = mat_halo.node_tree.nodes.get("Principled BSDF")
    if em_h:
        em_h.inputs["Base Color"].default_value = (0.0, 1.0, 0.2, 1.0)
        em_h.inputs["Emission Color"].default_value = (0.12, 1.0, 0.35, 1.0)
        em_h.inputs["Emission Strength"].default_value = 2.8

    col = scene.collection
    edge_mask = radial_edge_mask(CELL_SIZE, 0.80, 0.98)
    frames: list[np.ndarray] = []

    for fi in range(GRID * GRID):
        # Clear previous frame curves
        for obj in list(col.objects):
            if obj.type == "CURVE":
                bpy.data.objects.remove(obj, do_unlink=True)
        rng = random.Random(9100 + fi * 37)
        top = Vector((rng.uniform(-0.22, 0.22), 0.0, 1.05))
        bot = Vector((rng.uniform(-0.28, 0.28), 0.0, -1.05))
        main_pts = _subdivide_bolt(top, bot, 0.28, rng, depth=4)
        # Main razor-sharp core + wider plasma sheath
        _make_curve_bolt(f"Core_{fi}", main_pts, 0.019, mat_core, col)
        _make_curve_bolt(f"Halo_{fi}", main_pts, 0.044, mat_halo, col)

        # 4-6 fractal side branches
        n_br = rng.randint(4, 6)
        for bi in range(n_br):
            idx = rng.randint(2, len(main_pts) - 3)
            start = main_pts[idx]
            side = -1.0 if (bi % 2 == 0) else 1.0
            end = start + Vector((side * rng.uniform(0.32, 0.72), rng.uniform(-0.1, 0.1), -rng.uniform(0.24, 0.62)))
            end.x = max(-1.02, min(1.02, end.x))
            end.z = max(-1.02, min(1.02, end.z))
            b_pts = _subdivide_bolt(start, end, 0.14, rng, depth=3)
            _make_curve_bolt(f"BrC_{fi}_{bi}", b_pts, 0.009, mat_core, col)
            _make_curve_bolt(f"BrH_{fi}_{bi}", b_pts, 0.022, mat_halo, col)

        fp = TEMP_DIR / f"bolt_{fi:02d}.png"
        scene.render.filepath = str(fp)
        bpy.ops.render.render(write_still=True)
        arr = load_rgba(fp)
        glow_r = soft_box_blur(arr[:, :, 0], 2)
        glow_g = soft_box_blur(arr[:, :, 1], 4)
        r_ch = np.clip(arr[:, :, 0] * 1.35 + glow_r * 0.55, 0.0, 1.0)
        g_ch = np.clip(np.maximum(arr[:, :, 1], r_ch * 0.85) + glow_g * 0.95, 0.0, 1.0)
        b_ch = np.clip(glow_g * 0.45, 0.0, 1.0)
        a_out = np.clip(np.maximum(r_ch, g_ch * 0.92) * edge_mask, 0.0, 1.0)
        frames.append(np.stack([r_ch, g_ch, b_ch, a_out], axis=-1))

    compose_sheet(frames, out_path)
    print(f"BAKED {out_path.name}")


def bake_slash_arc(out_path: Path) -> None:
    """Generate crisp 1024x1024 calligraphic tapered anime crescent slash with speed streaks."""
    n = SHEET_SIZE
    y, x = np.mgrid[0:n, 0:n].astype(np.float32)
    u = (x + 0.5) / n * 2.0 - 1.0
    v = (y + 0.5) / n * 2.0 - 1.0
    r = np.sqrt(u * u + v * v)
    ang = np.arctan2(v, u)  # -pi..pi

    # Sweep arc centered near angle 0 spanning ~230 degrees
    ang_abs = np.abs(ang)
    arc_mask = np.clip(1.0 - (ang_abs - 0.15) / 1.95, 0.0, 1.0)
    taper = np.sin(np.clip((1.0 - ang_abs / 2.15), 0.0, 1.0) * math.pi * 0.5) ** 1.35

    # Sharp outer leading edge, sweeping inner comet tail
    radius_target = 0.66 + 0.06 * np.sin(ang * 2.0)
    band_w = 0.24 * taper + 0.015
    d_outer = r - radius_target
    outer_cut = np.clip(1.0 - np.maximum(0.0, d_outer) / 0.024, 0.0, 1.0)
    inner_fade = np.clip(1.0 + d_outer / np.maximum(0.02, band_w), 0.0, 1.0)
    crescent = outer_cut * (inner_fade ** 1.65) * (arc_mask > 0.001)

    # High-frequency angular brush striations for authentic hand-inked anime slash motion
    rng = np.random.default_rng(1103)
    striations = np.zeros_like(crescent)
    for freq, amp, ph in [(19.0, 0.30, 0.2), (37.0, 0.22, 1.1), (63.0, 0.14, 2.3), (111.0, 0.09, 0.7)]:
        striations += amp * (0.5 + 0.5 * np.sin((r - radius_target) * freq * 3.8 + ang * (freq * 0.12) + ph))
    striations = np.clip(0.55 + striations * 0.55, 0.2, 1.35)

    # Secondary razor trailing arc
    r2_d = np.abs(r - (0.48 + 0.03 * np.cos(ang * 3.0)))
    sub_arc = np.clip(1.0 - r2_d / (0.042 * taper + 0.004), 0.0, 1.0) * np.clip(1.0 - ang_abs / 1.75, 0.0, 1.0)

    # Leading razor-edge spark specks
    sparks = np.zeros_like(crescent)
    for _ in range(90):
        sa = rng.uniform(-1.6, 1.6)
        sr = rng.uniform(0.54, 0.86)
        sx, sy = math.cos(sa) * sr, math.sin(sa) * sr
        rad_s = rng.uniform(0.005, 0.017)
        d2 = (u - sx) ** 2 + (v - sy) ** 2
        sparks = np.maximum(sparks, np.exp(-d2 / (rad_s * rad_s)))

    # Strictly mask core/mid/edge to the sweeping crescent arc (zero closed back loop!)
    core = np.clip((outer_cut * np.clip(1.0 + d_outer / np.maximum(0.012, 0.045 * taper + 0.006), 0.0, 1.0) * (arc_mask > 0.001) * taper) * 1.35 + sparks * 0.9, 0.0, 1.0)
    mid = np.clip(crescent * striations + sub_arc * 0.85 + sparks * 0.7, 0.0, 1.0)
    edge = np.clip(crescent * 0.88 + sub_arc * 0.55, 0.0, 1.0)
    alpha = np.clip(np.maximum(core, np.maximum(mid, edge * 0.72)) * radial_edge_mask(n, 0.82, 0.98), 0.0, 1.0)

    save_rgba(np.stack([core, mid, edge, alpha], axis=-1), out_path)
    print(f"BAKED {out_path.name}")


def bake_smoke_ring(out_path: Path) -> None:
    """Render billowing 3D expanding shockwave dust/smoke ring in Cycles CPU."""
    clear_scene()
    scene = setup_render(SHEET_SIZE, samples=10, transparent=True)
    add_ortho_cam(scene, ortho_scale=3.2, loc=(0.0, 0.0, 4.0), rot=(0.0, 0.0, 0.0))

    bpy.ops.mesh.primitive_torus_add(
        major_segments=64,
        minor_segments=24,
        major_radius=1.02,
        minor_radius=0.34,
        location=(0.0, 0.0, 0.0),
    )
    torus = bpy.context.active_object
    mat = bpy.data.materials.new("SmokeRingVol")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emit = nt.nodes.new("ShaderNodeEmission")
    vol_abs = nt.nodes.new("ShaderNodeVolumeAbsorption")
    add_sh = nt.nodes.new("ShaderNodeAddShader")
    nt.links.new(emit.outputs[0], add_sh.inputs[0])
    nt.links.new(vol_abs.outputs[0], add_sh.inputs[1])
    nt.links.new(add_sh.outputs[0], out.inputs["Volume"])

    tc = nt.nodes.new("ShaderNodeTexCoord")
    noise = nt.nodes.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 5.4
    noise.inputs["Detail"].default_value = 8.0
    noise.inputs["Roughness"].default_value = 0.65
    noise.inputs["Distortion"].default_value = 1.25
    nt.links.new(tc.outputs["Object"], noise.inputs["Vector"])

    # Compute distance from torus centerline (radius 1.02 in XY)
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["Object"], sep.inputs["Vector"])
    comb_xy = nt.nodes.new("ShaderNodeCombineXYZ")
    nt.links.new(sep.outputs["X"], comb_xy.inputs["X"])
    nt.links.new(sep.outputs["Y"], comb_xy.inputs["Y"])
    xy_len = nt.nodes.new("ShaderNodeVectorMath")
    xy_len.operation = "LENGTH"
    nt.links.new(comb_xy.outputs["Vector"], xy_len.inputs[0])

    # Warp the shockwave ring radius with low/mid-frequency billowing noise so it reads like real dust, not a torus!
    warp_n = nt.nodes.new("ShaderNodeTexNoise")
    warp_n.inputs["Scale"].default_value = 3.2
    warp_n.inputs["Detail"].default_value = 5.0
    nt.links.new(tc.outputs["Object"], warp_n.inputs["Vector"])
    warp_map = nt.nodes.new("ShaderNodeMapRange")
    warp_map.inputs["From Min"].default_value = 0.0
    warp_map.inputs["From Max"].default_value = 1.0
    warp_map.inputs["To Min"].default_value = -0.22
    warp_map.inputs["To Max"].default_value = 0.22
    nt.links.new(warp_n.outputs["Fac"], warp_map.inputs["Value"])

    sub_r = nt.nodes.new("ShaderNodeMath")
    sub_r.operation = "SUBTRACT"
    sub_r.inputs[1].default_value = 1.02
    nt.links.new(xy_len.outputs["Value"], sub_r.inputs[0])
    add_w = nt.nodes.new("ShaderNodeMath")
    add_w.operation = "ADD"
    nt.links.new(sub_r.outputs["Value"], add_w.inputs[0])
    nt.links.new(warp_map.outputs["Result"], add_w.inputs[1])
    abs_r = nt.nodes.new("ShaderNodeMath")
    abs_r.operation = "ABSOLUTE"
    nt.links.new(add_w.outputs["Value"], abs_r.inputs[0])

    tube_fall = nt.nodes.new("ShaderNodeMapRange")
    tube_fall.clamp = True
    tube_fall.inputs["From Min"].default_value = 0.04
    tube_fall.inputs["From Max"].default_value = 0.42
    tube_fall.inputs["To Min"].default_value = 1.0
    tube_fall.inputs["To Max"].default_value = 0.0
    nt.links.new(abs_r.outputs["Value"], tube_fall.inputs["Value"])

    mult_d = nt.nodes.new("ShaderNodeMath")
    mult_d.operation = "MULTIPLY"
    nt.links.new(noise.outputs["Fac"], mult_d.inputs[0])
    nt.links.new(tube_fall.outputs["Result"], mult_d.inputs[1])

    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.16
    ramp.color_ramp.elements[0].color = (0.0, 0.0, 0.45, 1.0)
    el_m = ramp.color_ramp.elements.new(0.42)
    el_m.color = (0.25, 0.92, 0.85, 1.0)
    ramp.color_ramp.elements[2].position = 0.68
    ramp.color_ramp.elements[2].color = (1.0, 1.0, 1.0, 1.0)
    nt.links.new(mult_d.outputs["Value"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], emit.inputs["Color"])

    em_str = nt.nodes.new("ShaderNodeMapRange")
    em_str.clamp = True
    em_str.inputs["From Min"].default_value = 0.14
    em_str.inputs["From Max"].default_value = 0.62
    em_str.inputs["To Min"].default_value = 0.0
    em_str.inputs["To Max"].default_value = 2.5
    nt.links.new(mult_d.outputs["Value"], em_str.inputs["Value"])
    nt.links.new(em_str.outputs["Result"], emit.inputs["Strength"])

    dens_str = nt.nodes.new("ShaderNodeMapRange")
    dens_str.clamp = True
    dens_str.inputs["From Min"].default_value = 0.16
    dens_str.inputs["From Max"].default_value = 0.56
    dens_str.inputs["To Min"].default_value = 0.0
    dens_str.inputs["To Max"].default_value = 5.0
    nt.links.new(mult_d.outputs["Value"], dens_str.inputs["Value"])
    nt.links.new(dens_str.outputs["Result"], vol_abs.inputs["Density"])
    vol_abs.inputs["Color"].default_value = (0.12, 0.10, 0.12, 1.0)

    torus.data.materials.append(mat)
    fp = TEMP_DIR / "smoke_ring_raw.png"
    scene.render.filepath = str(fp)
    bpy.ops.render.render(write_still=True)
    arr = load_rgba(fp)
    lum = np.maximum(np.maximum(arr[:, :, 0], arr[:, :, 1]), arr[:, :, 2])
    a_out = np.clip(np.maximum(arr[:, :, 3], lum * 1.15) * radial_edge_mask(SHEET_SIZE, 0.78, 0.96), 0.0, 1.0)
    arr[:, :, 3] = a_out
    save_rgba(arr, out_path)
    print(f"BAKED {out_path.name}")


def main() -> None:
    VFX_DIR.mkdir(parents=True, exist_ok=True)
    TEMP_DIR.mkdir(parents=True, exist_ok=True)
    gdign = ROOT / "_temp" / ".gdignore"
    if not gdign.exists():
        gdign.write_text("", encoding="utf-8")

    outputs = [
        VFX_DIR / "fx_fire_flipbook.png",
        VFX_DIR / "fx_lightning_flipbook.png",
        VFX_DIR / "fx_frost_mist_flipbook.png",
        VFX_DIR / "fx_slash_arc.png",
        VFX_DIR / "fx_smoke_ring.png",
    ]
    bake_volumetric_fire_sheet(outputs[0])
    bake_lightning_sheet(outputs[1])
    bake_volumetric_frost_mist_sheet(outputs[2])
    bake_slash_arc(outputs[3])
    bake_smoke_ring(outputs[4])

    print("\n--- MARKDOWN ROWS ---")
    for p in outputs:
        data = p.read_bytes()
        sha = hashlib.sha256(data).hexdigest()
        print(
            f"| `game/assets/vfx/{p.name}` | Blender 4.3.2 Wave-11 VFX Texture (`1024×1024` RGBA) "
            f"| EclipseAscension Project (Blender 4.3.2, Gemini) | CC0 1.0 Universal / Project Original "
            f"| art_source/build_wave11_vfx_sheets.py | {len(data):,d} B | `{sha}` |"
        )


if __name__ == "__main__":
    main()
