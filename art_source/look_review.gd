extends SceneTree
# Freeze one actual warning pose per arena. Only the inspection views move the camera.
const Duel = preload("res://game/core/duel.gd")
var arena
var folder:String
var ledger:FileAccess
var faults := 0
var quick := false
var hd := false

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name()=="headless" or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(2)
		return
	folder = args[0]+"/"
	quick = args.has("quick")
	call_deferred("run")

func run():
	hd = root.size.x==1920
	if root.size!=Vector2i(1920,1080) and root.size!=Vector2i(1280,720):
		printerr("FAIL viewport ",root.size)
		quit(2)
		return
	ledger = FileAccess.open(folder+"samples.csv",FileAccess.WRITE)
	if not ledger:
		quit(2)
		return
	ledger.store_line("arena,preset,view,sample,draws,primitives,wall_us,gpu_ms,camera,fov,tick")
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
	for spec in [Duel.KNIGHT,Duel.DRAGON,Duel.EMPRESS]:
		arena.select_encounter(spec)
		for mode in (["normal"] if quick else ["normal","reduced","low"]):
			arena.profile.fields.low = mode=="low"
			arena.profile.fields.reduced = mode=="reduced"
			arena.settings()
			arena.launch(true,2088)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			arena.time = 0.0
			var d:Duel = arena.duel
			d.hero = Vector3.FORWARD
			d.boss = Vector3.FORWARD*7.0
			d.telegraph({"knight":"cleave","dragon":"landing","empress":"prism"}[spec.id])
			for i in 22: d.step()
			arena.hud.show()
			arena.refresh(0,true)
			if d.state!="wind": faults += 1
			await sample(spec.id,mode,"play")
			if hd:
				arena.hud.hide()
				var head:Vector3 = arena.hero.star.joints.head.global_position
				for gap in [2,5,12]:
					var target:Vector3 = head if gap==2 else d.hero+Vector3.UP*1.12
					var axis := Vector3(0.18,0.03,-1) if gap==2 else Vector3(0.19,0.16,1)
					arena.cam.fov = 22 if gap==2 else 40
					arena.cam.position = target+axis.normalized()*gap
					arena.cam.look_at(target)
					await sample(spec.id,mode,str(gap)+"m")
			print("LOOK ",spec.id," ",mode," ",root.size," faults=",faults)
	if ledger.get_error()!=OK: faults += 1
	ledger.close()
	arena.sound.silence()
	arena.queue_free()
	await process_frame
	quit(1 if faults else 0)

func sample(id:String,mode:String,view:String):
	for attempt in 3:
		if arena.mode=="pause":
			arena.change("play")
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		var rows := await measure(id,mode,view)
		if arena.mode=="play":
			for row in rows: ledger.store_csv_line(row)
			return
		print("REJECT ",id," ",view," pause ",attempt)
	faults += 1

func measure(id:String,mode:String,view:String) -> Array:
	var tag := id+"-"+mode+"-"+view
	var rows := []
	for i in (5 if quick else 32): await RenderingServer.frame_post_draw
	if OS.get_cmdline_user_args().has("verify"):
		var full := mode=="normal"
		var env:Environment = arena.stage.air
		var outline:bool = full and view!="12m"
		if env.ssao_enabled!=full or env.glow_enabled!=full or env.volumetric_fog_enabled or arena.hero.star.outlined!=outline:
			printerr("FAIL preset ",tag)
			faults += 1
		for surface in arena.hero.star.edged:
			if (surface.next_pass!=null)!=outline: faults += 1
	var rid := root.get_viewport_rid()
	var start := Time.get_ticks_usec()
	for i in (2 if quick else 96):
		await RenderingServer.frame_post_draw
		var finish := Time.get_ticks_usec()
		rows.append(PackedStringArray([id,mode,view,i,
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
			finish-start,RenderingServer.viewport_get_measured_render_time_gpu(rid),
			arena.cam.global_transform,arena.cam.fov,arena.duel.ticks]))
		start = finish
	if arena.mode!="play": return []
	var frame := root.get_texture().get_image()
	if arena.mode!="play" or arena.duel.ticks!=22 or frame.get_size()!=root.size or frame.save_png(folder+tag+".png")!=OK:
		printerr("FAIL ",tag," ",arena.mode)
		faults += 1
	return rows
