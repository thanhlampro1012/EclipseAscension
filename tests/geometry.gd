extends SceneTree
# Geometry-only inspection, not a render or a performance test.
var shapes := {}
var nodes := []
func _initialize():
	call_deferred("inspect")

func visit(n:Node):
	if n is Node3D and not n.visible: return
	if n is MeshInstance3D and n.material_override is StandardMaterial3D:
		var key := str(n.mesh.get_instance_id())
		if not shapes.has(key):
			var arr = n.mesh.surface_get_arrays(0)
			var idx = arr[Mesh.ARRAY_INDEX]
			var pts = arr[Mesh.ARRAY_VERTEX]
			var coords := []
			for v in pts: coords.append([v.x,v.y,v.z])
			shapes[key] = [coords,Array(idx) if idx!=null else range(coords.size())]
		var m = n.material_override
		var tr = n.global_transform
		nodes.append([key,[vec(tr.basis.x),vec(tr.basis.y),vec(tr.basis.z),vec(tr.origin)],m.albedo_color.to_html(false),m.emission_enabled])
	for child in n.get_children(): visit(child)

func vec(v):
	return [v.x,v.y,v.z]

func inspect():
	var scene = load("res://game/arena.tscn").instantiate()
	scene.profile.path = "user://geometry-%d.cfg"%OS.get_process_id()
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.launch(true)
	for k in ["opening","duel","phase"]:
		if k!="opening":
			scene.duel.hero.z = 1
			scene.duel.boss.z = -1.8
			scene.duel.telegraph("cleave")
			scene.duel.left = 18
			if k=="phase": scene.duel.phase = 2
		scene.refresh(0,true)
		nodes.clear()
		visit(scene)
		var c = scene.cam.global_transform
		var path = "user://"+k+".json"
		var file = FileAccess.open(path,FileAccess.WRITE)
		file.store_string(JSON.stringify([shapes,nodes,[vec(c.basis.x),vec(c.basis.y),vec(c.basis.z),vec(c.origin)],scene.cam.fov]))
		file.close()
		print(k," ",nodes.size()," meshes: ",ProjectSettings.globalize_path(path))
	quit()
