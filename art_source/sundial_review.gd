extends "res://tests/mvp_reference.gd"
# Render both sides of M06.5 with the same camera, warning age and input tape.
# Run with --resolution 1280x720 --fixed-fps 60 --script art_source/sundial_review.gd -- new_folder
var trace:FileAccess

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or DisplayServer.get_name()=="headless" or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(2)
		return
	folder = args[0]+"/"
	scene = "match"
	limit = LENGTH.match
	mode = "sundial"
	call_deferred("capture")

func shot(label:String):
	var file := folder+preset+"-"+label+".png"
	verify(root.get_texture().get_image().save_png(file)==OK,file)

func pose(move:String,view:int):
	reset()
	var d = arena.duel
	var axis := Vector3.BACK.rotated(Vector3.UP,view*TAU/8.0)
	d.hero = axis*(2.4 if move=="ring" else 1.34)
	d.boss = -d.hero
	d.facing = -axis
	d.telegraph(move)
	arena.refresh(0,true)
	arena.sound.play("warn",move)

func step(t:int):
	if arena.mode=="pause":
		resumes += 1
		arena.handle(KEY_ESCAPE)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	arena._physics_process(1.0/60)
	verify(arena.duel.ticks==t,"tick")

func capture():
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = folder+"review.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	trace = FileAccess.open(folder+"poses.csv",FileAccess.WRITE)
	if not trace:
		quit(2)
		return
	trace.store_line("preset,move,view,tick,hero,boss,hp,freeze,state,warning,camera")
	for quality in ["normal","reduced","low"]:
		preset = quality
		arena.profile.fields.low = preset=="low"
		arena.profile.fields.reduced = preset=="reduced"
		arena.settings()
		reset()
		for t in range(1,158):
			advance(t)
			await RenderingServer.frame_post_draw
			if t in [16,104,139,145,157]: shot(str(t))
		pose("ring",0)
		for t in range(1,117):
			step(t)
			await RenderingServer.frame_post_draw
			record(0)
			if t in [60,61,65,71,78,92,110,116]: shot("impact-"+str(t))
		for move in ["cleave","ring"]:
			for view in 8:
				pose(move,view)
				for t in range(1,44): step(t)
				verify(arena.fx.warning.visible,"rail")
				await RenderingServer.frame_post_draw
				record(view)
				shot(move+"-"+str(view))
	trace.close()
	arena.sound.silence()
	finish()

func record(view:int):
	var d = arena.duel
	trace.store_csv_line(PackedStringArray([preset,d.move,view,d.ticks,d.hero,d.boss,d.hp,d.freeze,d.state,arena.fx.warning.visible,arena.cam.transform]))
