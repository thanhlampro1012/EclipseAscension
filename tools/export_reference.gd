extends SceneTree
# Static geometry references, never loaded by the game.
var failed := false
func _initialize():
	call_deferred("export_all")

func copy_meshes(source:Node, dest:Node3D, prefix:String) -> int:
	var count := 0
	if source is Node3D and not source.visible: return 0
	if source is MeshInstance3D and source.material_override is StandardMaterial3D:
		var n := MeshInstance3D.new()
		var arrays = source.mesh.surface_get_arrays(0)
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		m.surface_set_material(0,source.material_override)
		n.mesh = m
		n.name = prefix+"_%03d" % dest.get_child_count()
		dest.add_child(n)
		n.owner = dest
		n.transform = source.global_transform
		count += 1
	for child in source.get_children():
		count += copy_meshes(child,dest,prefix)
	return count

func write_model(source:Node3D,label:String):
	var holder := Node3D.new()
	holder.name = label
	var count := copy_meshes(source,holder,label)
	var path := "res://art_source/"+label+".glb"
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_scene(holder,state)
	if err==OK: err = doc.write_to_filesystem(state,path)
	holder.free()
	var readback := GLTFState.new()
	if err==OK: err = doc.append_from_file(path,readback)
	if err!=OK or count<1 or readback.get_meshes().size()!=count:
		printerr("Invalid ",label," error ",err)
		failed = true
	else:
		print("GLB round trip ",label," meshes ",count)

func export_all():
	var scene = load("res://game/arena.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.duel.phase = 2
	scene.duel.state = "recover"
	scene.duel.left = 0
	scene.duel.duration = 60
	scene.refresh(0,true)
	for actor in [scene.hero,scene.knight]:
		actor.position = Vector3.ZERO
		actor.rotation = Vector3.ZERO
	for prop in scene.stage.relics: prop.visible = true
	write_model(scene.hero,"Warden")
	write_model(scene.knight,"Fallen_Knight_II")
	write_model(scene.stage,"Sunfall_Arena")
	scene.queue_free()
	await process_frame
	quit(1 if failed else 0)
