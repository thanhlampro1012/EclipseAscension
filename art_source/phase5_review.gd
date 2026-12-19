extends SceneTree
# Self-check capture & profiler for Phase 5 (Parry Brace vs Img 2, Aerial Spin vs Video, Q Tick 17 & 18 vs Img 5, Dragon Swoop vs Img 6).
const Duel = preload("res://game/core/duel.gd")

var arena
var folder:String
var ledger:FileAccess
var faults := 0

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name()=="headless" or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(2)
		return
	folder = args[0]+"/"
	call_deferred("run")

func run():
	ledger = FileAccess.open(folder+"metrics.csv",FileAccess.WRITE)
	if not ledger:
		quit(2)
		return
	ledger.store_line("scene,preset,sample,draws,primitives,wall_us,gpu_ms,tick")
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
		await shot_parry_brace(preset)
		await shot_aerial_dual(preset)
		await shot_q_poster(preset)
		await shot_q_cut(preset)
		await shot_dragon_swoop(preset)
	ledger.close()
	arena.sound.silence()
	print("PHASE5_REVIEW size=",root.size," faults=",faults)
	arena.queue_free()
	await process_frame
	quit(1 if faults else 0)

func ensure_play():
	if arena.mode=="pause": arena.change("play")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func record_shot(tag:String,preset:String):
	for attempt in 3:
		ensure_play()
		for i in 12: await RenderingServer.frame_post_draw
		var rid := root.get_viewport_rid()
		var rows := []
		var start := Time.get_ticks_usec()
		for i in 24:
			await RenderingServer.frame_post_draw
			var finish := Time.get_ticks_usec()
			rows.append(PackedStringArray([tag,preset,str(i),
				str(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))),
				str(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))),
				str(finish-start),
				"%.4f" % RenderingServer.viewport_get_measured_render_time_gpu(rid),
				str(arena.duel.ticks)]))
			start = finish
		if arena.mode=="play":
			if root.get_texture().get_image().save_png(folder+preset+"-"+tag+".png")!=OK:
				faults += 1
			for row in rows: ledger.store_csv_line(row)
			return
	faults += 1

func shot_parry_brace(preset:String):
	arena.select_encounter(Duel.KNIGHT)
	arena.profile.kits[0] = [0,0,0,0,0]
	arena.time = 0.0
	arena.launch(false,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.hero = Vector3.BACK*1.38
	d.boss = -d.hero
	d.telegraph("cleave")
	arena.refresh(0,true)
	for t in range(1,56):
		ensure_play()
		if t==50: arena.controls.press("parry")
		arena._physics_process(1.0/60.0)
	await record_shot("p5_parry_brace",preset)

func shot_aerial_dual(preset:String):
	arena.select_encounter(Duel.KNIGHT)
	arena.profile.kits[0] = [1,0,0,0,0]
	arena.time = 0.0
	arena.launch(true,2088)
	ensure_play()
	var d:Duel = arena.duel
	d.phase = 2
	d.bhp = 480
	d.hero = Vector3(0,0,1.65)
	d.boss = Vector3(0,0,-1.15)
	d.begin("recover",120)
	arena.refresh(0,true)
	for t in range(1,19):
		ensure_play()
		if t==1: arena.controls.press("jump")
		if t==5: arena.controls.press("light")
		if t==14:
			arena.controls.held_keys[KEY_D] = true
			arena.controls.press("light")
		if t==18: arena.controls.held_keys[KEY_D] = false
		arena._physics_process(1.0/60.0)
	arena.profile.kits[0] = [0,0,0,0,0]
	await record_shot("p5_aerial_dual",preset)

func shot_q_poster(preset:String):
	arena.select_encounter(Duel.KNIGHT)
	arena.profile.kits[0] = [0,0,0,0,0]
	arena.time = 0.0
	arena.launch(false,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.phase = 2
	d.bhp = 420
	d.energy = 100
	d.hero = Vector3(0,0,1.55)
	d.boss = Vector3(0,0,-1.45)
	d.begin("recover",90)
	arena.refresh(0,true)
	arena.handle(KEY_Q)
	for t in 17:
		ensure_play()
		arena._physics_process(1.0/60.0)
	await record_shot("p5_q_tick17",preset)

func shot_q_cut(preset:String):
	arena.select_encounter(Duel.KNIGHT)
	arena.profile.kits[0] = [0,0,0,0,0]
	arena.time = 0.0
	arena.launch(false,2088)
	arena.show_intro = false
	ensure_play()
	var d:Duel = arena.duel
	d.phase = 2
	d.bhp = 420
	d.energy = 100
	d.hero = Vector3(0,0,1.55)
	d.boss = Vector3(0,0,-1.45)
	d.begin("recover",90)
	arena.refresh(0,true)
	arena.handle(KEY_Q)
	for t in 18:
		ensure_play()
		arena._physics_process(1.0/60.0)
	await record_shot("p5_q_tick18",preset)

func shot_dragon_swoop(preset:String):
	arena.select_encounter(Duel.DRAGON)
	arena.profile.kits[0] = [0,0,0,0,0]
	arena.time = 0.0
	arena.launch(true,2088)
	ensure_play()
	var d:Duel = arena.duel
	d.phase = 2
	d.bhp = 460
	d.hero = Vector3.BACK*5.2
	d.boss = -d.hero
	d.telegraph("swoop")
	arena.refresh(0,true)
	for t in range(1,55):
		ensure_play()
		if t==52:
			arena.controls.held_keys[KEY_D] = true
			arena.controls.press("dash")
		if t==54: arena.controls.held_keys[KEY_D] = false
		arena._physics_process(1.0/60.0)
	await record_shot("p5_dragon_swoop",preset)
