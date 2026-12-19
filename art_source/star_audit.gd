extends "res://art_source/m06_preview.gd"

func _initialize():
	for path in ["warden/StarWarden","knight/StarKnight"]:
		var skin = load("res://game/assets/"+path+".glb").instantiate()
		var rig:Skeleton3D = skin.find_children("*","Skeleton3D",true,false)[0]
		print("BONES ",rig.get_concatenated_bone_names())
		for part in skin.find_children("*","MeshInstance3D",true,false):
			var info := {}
			for i in part.mesh.get_surface_count():
				var slot:String = part.mesh.surface_get_material(i).resource_name
				var data:Dictionary = RenderingServer.mesh_get_surface(part.mesh.get_rid(),i)
				info[slot] = data.get("lods",[]).size()
			print("PART ",part.name," LODs ",info)
		skin.free()
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		quit()
		return
	if args.size()!=2 or args[1] not in ["studio","turn"] or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		printerr("Expected new folder and studio|turn")
		quit(2)
		return
	folder = args[0]+"/"
	mode = args[1]
	call_deferred("live")

# Use the actual Vessel, weapon visibility, imported skins and material overrides.
class LiveActor extends "res://game/art/vessel.gd":
	var foe:bool

	func _init(is_enemy:bool):
		super(is_enemy)
		foe = is_enemy

	func exhibit(phase:int,twinned:bool):
		var d = preload("res://game/core/duel.gd").new(2088)
		d.boss = Vector3.FORWARD
		d.hero = Vector3.ZERO
		d.face = Vector3.FORWARD
		d.phase = phase
		equip_twins(twinned)
		pose(d,0.0)

func exhibit(i:int,phase:int):
	super.exhibit(i,phase)
	caption.text = "TINH VŨ   /   GLB     ·     "+("II" if phase==2 else "I")

func live():
	studio()
	for hostile in [false,true]:
		var actor := LiveActor.new(hostile)
		stage.add_child(actor)
		figures.append(actor)
	if mode=="turn":
		await turntable(5)
		verify(frame_count==96,"live views")
	else:
		# Use the same framing as Tall, plus the game lighting response.
		studies = [4,5]
		await portraits(5)
		verify(frame_count==9,"live portraits")
		columns = ["Tall"]
		sheet_of("pair",["pair-1","pair-2"],1088)
		sheet_of("outfit",["portrait","warden-front","knight-front"],896)
	for actor in figures: actor.free()
	print("CAPTURES ",frame_count," faults=",faults)
	quit(1 if faults else 0)
