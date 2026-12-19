extends SceneTree
# Independent of tools/check.py. Bound the entire snout in the attack direction,
# including the new teeth, instead of relying on the original two point samples.
const Duel = preload("res://game/core/duel.gd")
const Drake = preload("res://game/art/drake.gd")
var fire := Drake.new()
var rig:Skeleton3D
var shapes := {}
var faults := 0

func _initialize():
	call_deferred("run")

func collect():
	for id in ["head","jaw","throat"]:
		shapes[id] = PackedVector3Array()
	for part in rig.get_parent().find_children("*","MeshInstance3D",true,false):
		for i in part.mesh.get_surface_count():
			var arrays:Array = part.mesh.surface_get_arrays(i)
			var vertices:PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var binds:PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights:PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			for j in vertices.size():
				var index := binds[j*4]
				var key := String(part.skin.get_bind_name(index))
				if not shapes.has(key) or weights[j*4]<.999: continue
				shapes[key].append(part.skin.get_bind_pose(index)*vertices[j])
	for id in shapes:
		if shapes[id].is_empty(): faults += 1
		print("RIGID ",id," vertices=",shapes[id].size())

func world(id:String) -> Transform3D:
	return rig.global_transform*rig.get_bone_global_pose(rig.find_bone(id))

func run():
	root.add_child(fire)
	rig = fire.skin.rig
	collect()
	for phase in [1,2]:
		for move in ["breath","swoop","landing"]:
			for gap in [1.08,1.5,1.75,2.45,6.,11.]: probe(phase,move,gap)
	fire.free()
	print("DRAKE_MESH cases=36 faults=",faults)
	quit(1 if faults else 0)

func probe(phase:int,move:String,gap:float):
	var d := Duel.new(2088,Duel.DRAGON)
	d.phase = phase
	d.hero = Vector3.BACK*gap
	d.boss = Vector3.ZERO
	d.telegraph(move)
	var worst := INF
	var feet := {}
	var drift := 0.
	var socket := 0.
	var frames := d.duration+7
	for t in frames:
		d.step()
		fire.pose(d,t/60.)
		var axis := d.boss.direction_to(d.ground(d.hero))
		# A linear functional attains its maximum on a triangle at a vertex.
		# The support plane gives a lower bound on horizontal separation.
		for id in shapes:
			var pose := world(id)
			var unit := pose.basis.transposed()*axis
			var limit := (d.hero-pose.origin).dot(axis)
			var furthest := -INF
			var points:PackedVector3Array = shapes[id]
			for v in points: furthest = maxf(furthest,v.dot(unit))
			worst = minf(worst,limit-furthest)
		socket = maxf(socket,world("fx_mouth").origin.distance_to(fire.jaw.to_global(Vector3(0,.23,-.64))))
		if move=="breath":
			for id in ["foot_L","foot_R","foot_hind_L","foot_hind_R"]:
				var now := world(id).origin
				if t==0: feet[id] = now
				drift = maxf(drift,feet[id].distance_to(now))
	if worst<=Duel.HERO_RADIUS or drift>=.05 or socket>.0001: faults += 1
	print("MESH ",phase," ",move," ",gap," frames=",frames," min_m=",worst," foot_m=",drift," fx_m=",socket)
