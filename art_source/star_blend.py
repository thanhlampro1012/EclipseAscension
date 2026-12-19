"""Build the Tinh Vu skins in Blender 4.3 from star_source.gd's local geometry."""
import json
import math
import sys
from collections import defaultdict
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Vector

WORK = Path(sys.argv[sys.argv.index("--") + 1])
CRAFT = "--craft" in sys.argv
if CRAFT:
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import atelier
SLOTS = ("steel", "silk", "hair", "face")
ROT = Matrix.Rotation(math.pi / 2, 4, "X")


def armature(joints):
    data = bpy.data.armatures.new("TinhVu")
    rig = bpy.data.objects.new("Rig", data)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    for name, (_, x, y, z) in joints.items():
        bone = data.edit_bones.new(name)
        bone.head = (x, -z, y)
        bone.tail = bone.head + Vector((0, 0, 0.07))
        bone.matrix = Matrix.Translation(bone.head) @ ROT
    for name, (parent, *_) in joints.items():
        if parent:
            data.edit_bones[name].parent = data.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    return rig


def inset(parts, joints, bone, center, size, color, steps=12):
    """Contoured rings for the flex zones, avoiding a flat cap at a bent joint."""
    origin = Vector(joints[bone][1:]) + Vector(center)
    pts, indices = [], []
    rings = [(-1, .12), (-.78, .63), (-.35, .94), (0, 1), (.35, .94), (.78, .63), (1, .12)]
    for k, (v, radius) in enumerate(rings):
        for i in range(steps):
            a = math.tau*i/steps
            pt = origin + Vector((math.sin(a)*radius*size[0], v*size[1], math.cos(a)*radius*size[2]))
            pts.append([*pt, *color, 1, 0, 0])
            if k:
                a0 = (k-1)*steps+i
                a1 = (k-1)*steps+(i+1)%steps
                indices.extend([a0,a0+steps,a1+steps,a0,a1+steps,a1])
    parts.append([bone, "steel", pts, indices])


def detail(groups, joints, knight):
    gold = (.82, .47, .16) if not knight else (.76, .31, .10)
    coat = (.014, .035, .084) if not knight else (.105, .016, .035)
    for side in ("_L","_R"):
        inset(groups["body"], joints, "elbow"+side, (0,0,0), (.052,.058,.057), coat)
        inset(groups["body"], joints, "knee"+side, (0,-.008,-.01), (.057,.066,.064), coat)
        inset(groups["body"], joints, "knee"+side, (0,-.025,-.075), (.039,.06,.021), gold)
        inset(groups["body"], joints, "knee"+side, (0,-.022,-.087), (.031,.048,.016), coat)
        if CRAFT:
            continue
        # Each finger has its own curved knuckle and a narrow gold band.
        group = "body" if side=="_R" or knight else "free_hand"
        hand = "hand_L" if side=="_L" else "grip_R"
        for i in range(4):
            pos = (.007, .038-.025*i, -.044)
            inset(groups[group], joints, hand, pos, (.031,.011,.015), gold if i==0 else coat,8)
            if side=="_L" and not knight:
                inset(groups["twin_left"], joints, "grip_L", pos, (.031,.011,.015), gold if i==0 else coat,8)
    if not knight and not CRAFT:
        # Match each curved edge to Vessel's 13 cm ribbon offset. The first
        # 32 cm, including the crossguard, knuckles and grip, remain fixed.
        for group in ("twin_left","twin_right"):
            for bone, _, vertices, _ in groups[group]:
                for point in vertices:
                    distance = point[1] - joints[bone][2]
                    t = max(0., min(1., (distance-.32)/(1.13-.32)))
                    point[0] += (.13-.091)*t*t*t


def surface(name, parts, rig, materials):
    verts, faces, colors, slots, local = [], [], [], [], []
    assignments = defaultdict(list)
    for bone, slot, points, indices in parts:
        # Weld seams within one piece only. Separate metal plates must stay rigid.
        unique = {}
        remap = []
        for x,y,z,r,g,b,a,u,v,*weights in points:
            key = tuple(round(t,6) for t in (x,y,z))
            if key not in unique:
                unique[key] = len(verts)
                for joint, weight in (weights[0] if weights else {bone:1.0}).items():
                    if weight > 0:
                        assignments[joint,weight].append(len(verts))
                verts.append((x,-z,y))
                colors.append((r,g,b,a))
                local.append((.5+u,.5-v))
            remap.append(unique[key])
        for i in range(0,len(indices),3):
            # Godot front faces use the opposite winding to Blender.
            tri = tuple(remap[j] for j in reversed(indices[i:i+3]))
            if len(set(tri))==3:
                faces.append(tri)
                slots.append(next(k for k,m in enumerate(materials) if m.name==slot))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    obj = bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    for material in materials:
        mesh.materials.append(material)
    for poly,slot in zip(mesh.polygons,slots):
        poly.material_index = slot
        poly.use_smooth = True
    paint = mesh.color_attributes.new(name="Paint", type="FLOAT_COLOR", domain="POINT")
    paint.data.foreach_set("color",np.asarray(colors,dtype=np.float32).ravel())
    mesh.color_attributes.active_color = paint
    mesh.uv_layers.new(name="Atlas")
    uv = mesh.uv_layers.new(name="Local")
    uv.data.foreach_set("uv",np.asarray([local[l.vertex_index] for l in mesh.loops],dtype=np.float32).ravel())
    mesh.uv_layers.active_index = 0
    mesh.uv_layers[0].active_render = True
    mesh.update()
    for (key,weight), ids in assignments.items():
        group = obj.vertex_groups.get(key) or obj.vertex_groups.new(name=key)
        group.add(ids,weight,"REPLACE")
    obj.parent = rig
    obj.modifiers.new("Articulation","ARMATURE").object = rig
    return obj


def unwrap(objects):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=1.14, island_margin=.0012, margin_method="ADD", scale_to_bounds=True)
    bpy.ops.object.mode_set(mode="OBJECT")
    for obj in objects:
        uv = np.empty(len(obj.data.loops)*2, dtype=np.float32)
        obj.data.uv_layers[0].data.foreach_get("uv",uv)
        assert np.isfinite(uv).all() and uv.min()>=-.0001 and uv.max()<=1.0001
        assert uv.max()-uv.min()>.001


def bake(name, materials, size):
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 4
    scene.cycles.use_denoising = False
    result = []
    for mode in (("NORMAL","AO","ROUGHNESS") if CRAFT else ("NORMAL","AO")):
        image = bpy.data.images.new(mode,size,size,alpha=False,float_buffer=True)
        image.colorspace_settings.name = "Non-Color"
        for mat in materials:
            nodes = mat.node_tree.nodes
            tex = nodes.new("ShaderNodeTexImage")
            tex.image = image
            nodes.active = tex
        bpy.ops.object.bake(type=mode,margin=2,margin_type="EXTEND",use_clear=True)
        buf = np.empty(size*size*4,dtype=np.float32)
        image.pixels.foreach_get(buf)
        result.append(buf.reshape((-1,4)))
        for mat in materials:
            mat.node_tree.nodes.remove(mat.node_tree.nodes.active)
    normal,ao = result[:2]
    valid = result[2][:,0]>.01 if CRAFT else normal[:,2]>.1
    normal[~valid,:2] = .5
    normal[:,2] = np.where(valid,ao[:,0],1.)
    normal[:,3] = np.where(valid,result[2][:,0],1.) if CRAFT else 1.
    assert np.isfinite(normal).all() and np.ptp(ao[:,0])>.1
    print("Baked",name, "normal XY std",normal[valid,:2].std(),"AO",normal[valid,2].mean(),flush=True)
    image = bpy.data.images.new("Detail",size,size,alpha=CRAFT)
    if CRAFT:
        image.alpha_mode = "CHANNEL_PACKED"
    image.colorspace_settings.name = "Non-Color"
    image.pixels.foreach_set(normal.ravel())
    image.filepath_raw = str(WORK/(name+".png"))
    image.file_format = "PNG"
    image.save()


def export_skin(name):
    # Blender 4.3 drops COLOR_0.a when a linked Base Color has no Alpha link.
    # Export the active RGBA attribute instead. Keep every material opaque.
    restore = []
    if CRAFT:
        for mat in bpy.data.materials:
            if not mat.use_nodes:
                continue
            bsdf = mat.node_tree.nodes.get("Principled BSDF")
            if not bsdf or not bsdf.inputs["Base Color"].is_linked:
                continue
            link = bsdf.inputs["Base Color"].links[0]
            restore.append((mat.node_tree.links,link.from_socket,link.to_socket))
            mat.node_tree.links.remove(link)
    bpy.ops.export_scene.gltf(filepath=str(WORK/(name+".glb")),export_format="GLB",export_animations=False,
        export_vertex_color="ACTIVE",export_skins=True,export_materials="EXPORT",export_texcoords=True)
    for links,source,target in restore:
        links.new(source,target)


def build(name):
    print("Building",name,flush=True)
    if CRAFT and "--export-only" in sys.argv:
        bpy.ops.wm.open_mainfile(filepath=str(WORK/(name+".blend")))
        export_skin(name)
        return
    bpy.ops.wm.read_factory_settings(use_empty=True)
    data = (json.loads((WORK/"source"/(name+".json")).read_text(encoding="utf-8"))
            if name in ("Warden","Knight") else {"groups":{"body":[]},"rig":{}})
    groups, joints = data["groups"],data["rig"]
    if CRAFT:
        if name in ("Warden","Knight"):
            detail(groups,joints,name=="Knight")
        atelier.model(name,groups,joints)
    else:
        detail(groups,joints,name=="Knight")
    rig = armature(joints)
    materials = []
    for slot in (atelier.slots(name) if CRAFT else SLOTS):
        mat = bpy.data.materials.new(slot)
        mat.use_nodes = True
        mat.use_backface_culling = True
        nodes,links = mat.node_tree.nodes,mat.node_tree.links
        bsdf = nodes.get("Principled BSDF")
        paint = nodes.new("ShaderNodeVertexColor")
        paint.layer_name = "Paint"
        links.new(paint.outputs["Color"],bsdf.inputs["Base Color"])
        if CRAFT:
            atelier.finish(slot,nodes,links,paint,bsdf)
        if slot=="steel":
            bevel = nodes.new("ShaderNodeBevel")
            bevel.inputs["Radius"].default_value = .0017
            bevel.samples = 3
            links.new(bevel.outputs["Normal"],bsdf.inputs["Normal"])
        materials.append(mat)
    objects = [surface(group, parts,rig,materials) for group,parts in groups.items()]
    print("Triangles",[(o.name,len(o.data.polygons)) for o in objects],flush=True)
    if CRAFT:
        atelier.check(name,objects)
        if "--draft" in sys.argv:
            return
    unwrap(objects)
    bpy.ops.wm.save_as_mainfile(filepath=str(WORK/(name+".blend")),compress=True)
    export_skin(name)
    bake(name, materials, 2048 if CRAFT or name=="Knight" else 1024)


for character in [a for a in sys.argv[sys.argv.index("--")+2:] if not a.startswith("--")] or ("Warden","Knight"):
    build(character)
