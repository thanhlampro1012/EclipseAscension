extends Node3D

var inks := {}
var shapes := {}

func ink(hex:String) -> StandardMaterial3D:
	if not inks.has(hex):
		var m := StandardMaterial3D.new()
		var glow := hex.begins_with("+")
		m.albedo_color = Color(hex.trim_prefix("+"))
		m.metallic = 0.24 if not glow else 0.0
		m.roughness = 0.52
		if glow:
			m.emission_enabled = true
			m.emission = m.albedo_color
			m.emission_energy_multiplier = 2.35
		inks[hex] = m
	return inks[hex]

func joint(parent:Node3D, pos:Vector3) -> Node3D:
	var pivot := Node3D.new()
	parent.add_child(pivot)
	pivot.position = pos
	return pivot

func place(parent:Node3D, shape:Mesh, pos:Vector3, tint:String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = shape
	node.material_override = ink(tint)
	parent.add_child(node)
	node.position = pos
	if tint.begins_with("+"): node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func block(p:Node3D, pos:Vector3, size:Vector3, tint:String) -> MeshInstance3D:
	if not shapes.has("box"): shapes.box = BoxMesh.new()
	var obj := place(p,shapes.box,pos,tint)
	obj.scale = size
	return obj

func column(p:Node3D,pos:Vector3,base:float,top:float,h:float,tint:String,sides:=8) -> MeshInstance3D:
	var key := str([base,top,h,sides])
	if not shapes.has(key):
		var m := CylinderMesh.new()
		m.bottom_radius = base
		m.top_radius = top
		m.height = h
		m.radial_segments = sides
		m.rings = 1
		shapes[key] = m
	return place(p,shapes[key],pos,tint)

func hoop(p:Node3D,pos:Vector3,r:float,w:float,tint:String) -> MeshInstance3D:
	var key := str([r,w])
	if not shapes.has(key):
		var m := TorusMesh.new()
		m.inner_radius = r-w
		m.outer_radius = r+w
		m.rings = 80
		m.ring_segments = 6
		shapes[key] = m
	return place(p,shapes[key],pos,tint)

# Convex outline in XY. Centre ridge produces a pair of faceted faces.
func facet(p:Node3D,pos:Vector3,outline:Array,depth:float,tint:String) -> MeshInstance3D:
	var key := str([outline,depth])
	if not shapes.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var center := Vector3.ZERO
		var points := PackedVector3Array()
		for i in range(0,outline.size(),2):
			var pt := Vector3(outline[i],outline[i+1],0)
			points.append(pt)
			center += pt
		center /= points.size()
		for sign_z in [-1.0,1.0]:
			var peak:Vector3 = center + Vector3.BACK*depth*sign_z
			for i in points.size():
				var a := points[i]
				var b := points[(i+1)%points.size()]
				var n := (b-peak).cross(a-peak).normalized()
				if n.z*sign_z < 0:
					var tmp := a
					a = b
					b = tmp
					n = -n
				for v in [a,b,peak]:
					st.set_normal(n)
					st.add_vertex(v)
		shapes[key] = st.commit()
	return place(p,shapes[key],pos,tint)

func shard(p:Node3D,pos:Vector3,w:float,h:float,tint:String) -> MeshInstance3D:
	return facet(p,pos,[0,h,-w,0,0,-h*0.42,w,0],w*0.7,tint)
