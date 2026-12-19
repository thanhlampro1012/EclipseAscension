#!/usr/bin/env python3
"""Convert Mixamo .fbx animation clips or external .fbx/.obj 3D models into
Godot 4.7-ready .glb files for ECLIPSE: Ascension (Direction-1 Pipeline).

Usage examples (Windows PowerShell):
  1. Pack a folder of Mixamo .fbx animations into custom_assets/animations/mixamo_pack.glb:
     python tools/prepare_anime_assets.py anims "D:\\Downloads\\mixamo_sword"

  2. Convert a single .fbx/.obj character or boss into custom_assets/heroes/hero_0.glb:
     python tools/prepare_anime_assets.py model "D:\\Downloads\\char.fbx" "custom_assets\\heroes\\hero_0.glb"
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BLENDER_CANDIDATES = [
    os.environ.get("BLENDER_BIN", ""),
    r"C:\Users\thanh\AppData\Local\EclipseAscension\tools\blender-4.3.2-windows-x64\blender.exe",
    r"C:\Program Files\Blender Foundation\Blender 4.3\blender.exe",
    r"C:\Program Files\Blender Foundation\Blender 4.2\blender.exe",
]


def find_blender() -> str:
    for c in BLENDER_CANDIDATES:
        if c and Path(c).is_file():
            return c
    raise FileNotFoundError("Khong tim thay blender.exe. Hay dat bien moi truong BLENDER_BIN.")


BLENDER_ANIM_SCRIPT = r"""
import os, sys, bpy
from pathlib import Path

args = sys.argv[sys.argv.index("--") + 1:]
in_dir = Path(args[0])
out_glb = Path(args[1])

bpy.ops.wm.read_factory_settings(use_empty=True)
fbx_files = sorted(list(in_dir.glob("*.fbx")) + list(in_dir.glob("*.FBX")))
if not fbx_files:
    print("ERROR: Khong tim thay file .fbx nao trong", in_dir)
    sys.exit(2)

master_arm = None
packed_actions = []

for idx, fbx in enumerate(fbx_files):
    before_objs = set(bpy.data.objects)
    before_acts = set(bpy.data.actions)
    bpy.ops.import_scene.fbx(filepath=str(fbx), automatic_bone_orientation=False, use_anim=True)
    new_objs = [o for o in bpy.data.objects if o not in before_objs]
    new_acts = [a for a in bpy.data.actions if a not in before_acts]

    stem = fbx.stem.lower().replace(" ", "_").replace("-", "_")
    arm = next((o for o in new_objs if o.type == "ARMATURE"), None)
    if master_arm is None and arm is not None:
        master_arm = arm
        # Remove heavy meshes if we only want a super lightweight animation pack
        for o in list(new_objs):
            if o.type == "MESH":
                bpy.data.objects.remove(o, do_unlink=True)
    else:
        for o in list(new_objs):
            bpy.data.objects.remove(o, do_unlink=True)

    for act in new_acts:
        act.name = stem
        act.use_fake_user = True
        packed_actions.append(act)

if master_arm is None or not packed_actions:
    print("ERROR: Khong trich xuat duoc Armature/Action nao tu thu muc FBX.")
    sys.exit(3)

if master_arm.animation_data is None:
    master_arm.animation_data_create()
master_arm.animation_data.action = packed_actions[0]
for act in packed_actions:
    track = master_arm.animation_data.nla_tracks.new()
    track.name = act.name
    strip = track.strips.new(act.name, int(act.frame_range[0]), act)
    strip.name = act.name

out_glb.parent.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(
    filepath=str(out_glb),
    export_format="GLB",
    export_animations=True,
    export_nla_strips=True,
    export_nla_strips_merged_animation_name="",
    export_animation_mode="NLA_TRACKS",
    export_yup=True,
)
print(f"OK: Da dong goi {len(packed_actions)} animation vao {out_glb}")
"""

BLENDER_MODEL_SCRIPT = r"""
import sys, bpy
from pathlib import Path

args = sys.argv[sys.argv.index("--") + 1:]
src = Path(args[0])
out_glb = Path(args[1])

bpy.ops.wm.read_factory_settings(use_empty=True)
ext = src.suffix.lower()
if ext == ".fbx":
    bpy.ops.import_scene.fbx(filepath=str(src), use_anim=True)
elif ext == ".obj":
    bpy.ops.wm.obj_import(filepath=str(src))
elif ext in (".glb", ".gltf", ".vrm"):
    bpy.ops.import_scene.gltf(filepath=str(src))
else:
    print("ERROR: Dinh dang khong ho tro:", ext)
    sys.exit(2)

out_glb.parent.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(
    filepath=str(out_glb),
    export_format="GLB",
    export_texcoords=True,
    export_normals=True,
    export_materials="EXPORT",
    export_animations=True,
    export_yup=True,
)
print("OK: Da chuyen doi thanh cong ->", out_glb)
"""


def main() -> int:
    if len(sys.argv) < 3 or sys.argv[1] not in ("anims", "model"):
        print(__doc__)
        return 1
    blender = find_blender()
    mode = sys.argv[1]
    src = Path(sys.argv[2]).resolve()
    if mode == "anims":
        out = Path(sys.argv[3]).resolve() if len(sys.argv) > 3 else (ROOT / "custom_assets" / "animations" / "mixamo_pack.glb")
        script = BLENDER_ANIM_SCRIPT
    else:
        out = Path(sys.argv[3]).resolve() if len(sys.argv) > 3 else (ROOT / "custom_assets" / "heroes" / f"{src.stem}.glb")
        script = BLENDER_MODEL_SCRIPT

    with tempfile.NamedTemporaryFile("w", suffix=".py", delete=False, encoding="utf-8") as tf:
        tf.write(script)
        script_path = Path(tf.name)
    try:
        res = subprocess.run([blender, "--background", "--python", str(script_path), "--", str(src), str(out)])
        return res.returncode
    finally:
        script_path.unlink(missing_ok=True)


if __name__ == "__main__":
    raise SystemExit(main())
