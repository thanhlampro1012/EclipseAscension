extends RefCounted
# Measure the imported, single-weight Star skin in each joint's bind space.
# Keep this independent of gameplay volumes and procedural reference meshes.
const PARTS := ["star_spine","star_head","star_foot_L","star_foot_R"]
var actor
var trees := {}
var bounds := {}
var blade := PackedVector3Array()
var blade_bounds := AABB()
var tip := Vector3.ZERO
var foot_points := {}
var valid := true

func _init(vessel):
	actor = vessel
	var faces := {}
	for id in PARTS: faces[id] = PackedVector3Array()
	collect(actor.star.visual.body,faces,false)
	collect(actor.star.visual.single,faces,true)
	for vertex in blade: blade_bounds = blade_bounds.expand(vertex)
	for id in PARTS:
		var points:PackedVector3Array = faces[id]
		if points.is_empty():
			valid = false
			continue
		if id.begins_with("star_foot"):
			foot_points[id] = points
			continue
		var box := AABB(points[0],Vector3.ZERO)
		for v in points: box = box.expand(v)
		bounds[id] = box
		var tree := TriangleMesh.new()
		if not tree.create_from_faces(points): valid = false
		trees[id] = tree
	valid = valid and blade.size()>100 and absf(tip.y-(1.92 if actor.enemy else 1.56))<0.001

func collect(piece:MeshInstance3D,faces:Dictionary,weapon:bool):
	var skin := piece.skin
	for surface in piece.mesh.get_surface_count():
		var arrays := piece.mesh.surface_get_arrays(surface)
		var vertices:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var weights:PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var bones:PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var indices:PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var seen := {}
		for tri in range(0,indices.size(),3):
			var bind := bones[indices[tri]*4]
			var id := String(skin.get_bind_name(bind))
			if not weapon and not faces.has(id): continue
			var rest := skin.get_bind_pose(bind)
			for i in 3:
				var a := indices[tri+i]
				if bones[a*4]!=bind or not is_equal_approx(weights[a*4],1.0): valid = false
				var p := rest*vertices[a]
				if not weapon:
					faces[id].append(p)
					continue
				if id!="star_grip_R": valid = false
				if p.y>tip.y: tip = p
				var b := indices[tri+(i+1)%3]
				var edge := Vector2i(mini(a,b),maxi(a,b))
				if seen.has(edge): continue
				seen[edge] = true
				var q := rest*vertices[b]
				# Exclude hilt, fingers and guard. Clip crossing edges at the base.
				if maxf(p.y,q.y)<=0.33: continue
				if p.y<0.33: p = p.lerp(q,(0.33-p.y)/(q.y-p.y))
				if q.y<0.33: q = q.lerp(p,(0.33-q.y)/(p.y-q.y))
				if p.distance_squared_to(q)>0.0000000001:
					blade.append(p)
					blade.append(q)

func world(id:String) -> Transform3D:
	var rig:Skeleton3D = actor.pair.bones
	return actor.global_transform*rig.get_bone_global_pose(rig.find_bone(id))

func minimum_y() -> float:
	var lowest := INF
	for id in foot_points:
		var pose := world(id)
		for v in foot_points[id]:
			lowest = minf(lowest,(pose*v).y)
	return lowest

func blade_y(grip:Transform3D) -> float:
	# A conservative lower bound is enough unless the box touches the floor.
	var low := (grip*blade_bounds).position.y
	if low>0: return low
	low = INF
	for v in blade: low = minf(low,(grip*v).y)
	return low

func crossing(other) -> String:
	var grip := world("star_grip_R")
	for id in other.trees:
		var local:Transform3D = other.world(id).affine_inverse()*grip
		var box:AABB = other.bounds[id]
		if not box.intersects(local*blade_bounds): continue
		var tree:TriangleMesh = other.trees[id]
		for i in range(0,blade.size(),2):
			var p := local*blade[i]
			var q := local*blade[i+1]
			if not tree.intersect_segment(p,q).is_empty(): return id
	return ""
