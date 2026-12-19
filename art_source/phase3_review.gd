extends SceneTree
# Self-check capture & GPU profiler for Phase 3 arenas (Normal, F1, Low).
# Usage: godot --resolution 1280x720 --fixed-fps 60 --disable-vsync --audio-driver Dummy --script art_source/phase3_review.gd -- <out_dir>
const Duel = preload("res://game/core/duel.gd")

var arena
var folder:String
var ledger:FileAccess
var faults := 0

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name()=="headless" or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		printerr("Pass a new output directory and run with a renderer.")
		quit(2)
		return
	folder = args[0]+"/"
	call_deferred("run")

func run():
	ledger = FileAccess.open(folder+"metrics.csv",FileAccess.WRITE)
	if not ledger:
		quit(2)
		return
	ledger.store_line("scene,preset,sample,draws,primitives,wall_us,gpu_ms,camera,fov,tick")
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = folder+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	arena.profile.fields.sound = false
	arena.profile.fields.normal = 4266
	arena.profile.record("dragon",false,4462)
	for preset in ["normal","reduced","low"]:
		arena.profile.fields.low = preset=="low"
		arena.profile.fields.reduced = preset=="reduced"
		arena.settings()
		await capture_sunfall_open(preset)
		await capture_sunfall_wave(preset)
		await capture_furnace_quake(preset)
		await capture_furnace_lane(preset)
		await capture_mirror_hall(preset)
	ledger.close()
	arena.sound.silence()
	print("PHASE3_REVIEW size=",root.size," faults=",faults)
	arena.queue_free()
	await process_frame
	quit(1 if faults else 0)

func ensure_play():
	if arena.mode=="pause":
		arena.change("play")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func record_scene(tag:String,preset:String):
	for attempt in 3:
		ensure_play()
		for i in 24: await RenderingServer.frame_post_draw
		var rid := root.get_viewport_rid()
		var rows := []
		var start := Time.get_ticks_usec()
		for i in 64:
			await RenderingServer.frame_post_draw
			var finish := Time.get_ticks_usec()
			rows.append(PackedStringArray([tag,preset,str(i),
				str(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))),
				str(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))),
				str(finish-start),
				"%.4f" % RenderingServer.viewport_get_measured_render_time_gpu(rid),
				str(arena.cam.global_transform),
				"%.2f" % arena.cam.fov,
				str(arena.duel.ticks)]))
			start = finish
		if arena.mode=="play":
			var img := root.get_texture().get_image()
			if img.save_png(folder+preset+"-"+tag+".png")!=OK:
				faults += 1
			for row in rows: ledger.store_csv_line(row)
			return
	printerr("FAIL pause ",tag," ",preset)
	faults += 1

func capture_sunfall_open(preset:String):
	arena.select_encounter(Duel.KNIGHT)
	arena.time = 0.0
	arena.launch(false,2088)
	arena.show_intro = false
	ensure_play()
	arena._physics_process(1.0/60.0)
	await record_scene("sunfall_open",preset)

func capture_sunfall_wave(preset:String):
	arena.select_encounter(Duel.KNIGHT)
	arena.time = 0.0
	arena.launch(true,2088)
	ensure_play()
	var d:Duel = arena.duel
	d.hero = Vector3(0,0,2.6)
	d.boss = Vector3(0,0,-2.2)
	d.facing = Vector3.FORWARD
	d.telegraph("ring")
	arena.refresh(0,true)
	for t in range(1,66):
		ensure_play()
		if t==46: arena.handle(KEY_SPACE)
		arena._physics_process(1.0/60.0)
	await record_scene("sunfall_wave",preset)

func capture_furnace_quake(preset:String):
	arena.select_encounter(Duel.DRAGON)
	arena.time = 0.0
	arena.launch(true,2088)
	ensure_play()
	var d:Duel = arena.duel
	d.phase = 2
	d.bhp = 480
	d.hero = Vector3(0,0,3.6)
	d.boss = Vector3(0,0,-1.1)
	d.facing = Vector3.FORWARD
	d.telegraph("landing")
	arena.refresh(0,true)
	for t in range(1,79):
		ensure_play()
		if t==58: arena.handle(KEY_SPACE)
		arena._physics_process(1.0/60.0)
	await record_scene("furnace_quake",preset)

func capture_furnace_lane(preset:String):
	arena.select_encounter(Duel.DRAGON)
	arena.time = 0.0
	arena.launch(true,2088)
	ensure_play()
	var d:Duel = arena.duel
	d.phase = 2
	d.bhp = 495
	d.hero = Vector3.BACK*6.0
	d.boss = Vector3.ZERO
	d.telegraph("breath")
	arena.refresh(0,true)
	for t in range(1,136):
		ensure_play()
		var cmd:String = {95:"parry",122:"echo"}.get(t,"")
		if cmd!="": arena.controls.press(cmd)
		arena._physics_process(1.0/60.0)
	await record_scene("furnace_lane",preset)

func capture_mirror_hall(preset:String):
	arena.select_encounter(Duel.EMPRESS)
	arena.time = 0.0
	arena.launch(true,2088)
	ensure_play()
	var d:Duel = arena.duel
	d.phase = 2
	d.bhp = 400
	d.boss = Vector3(-1.4,0,-2.6)
	d.hero = Vector3(0.9,0,4.5)
	d.mirrors.cursor = 3
	d.telegraph("prism")
	arena.refresh(0,true)
	for t in range(1,57):
		ensure_play()
		arena._physics_process(1.0/60.0)
	await record_scene("mirror_hall",preset)
