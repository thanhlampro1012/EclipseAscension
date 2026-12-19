extends SceneTree
# M06.9. One continuous gameplay take with a failed parry, a real retry and progression.
const Driver = preload("res://tests/dragon_replay.gd")
const SEED := 2088
const LIMIT := 60*300
var arena
var trace:FileAccess
var frame := 0
var resumes := 0
var checking := false
var failed := false
var preset := ""
var draws:FileAccess
var impact_frame := -100

func _initialize():
	var args := OS.get_cmdline_user_args()
	checking = DisplayServer.get_name()=="headless"
	if args.size()==2 and not checking and args[1] in ["normal","low","reduced"]:
		preset = args[1]
	elif args.size()!=1:
		printerr("Expected an output directory and optionally normal, low or reduced for Q stills")
		quit(2)
		return
	if DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		printerr("Expected a fresh output directory")
		quit(2)
		return
	call_deferred("record",args[0]+"/")

func capture(menu:="",press:="",forward:=false):
	if frame>=LIMIT:
		failed = true
		return
	var d = arena.duel
	if arena.mode=="pause":
		resumes += 1
		arena.handle(KEY_ESCAPE)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var active:bool = arena.mode=="play"
	var before:int = d.ticks
	if active:
		arena.controls.held_keys[KEY_W] = forward
		arena.controls.press(press)
	arena._physics_process(1.0/60)
	if active and d.ticks!=before+1: failed = true
	var events := "+".join(d.events.map(func(e): return e.id)) if active else ""
	frame += 1
	trace.store_csv_line(PackedStringArray([frame,menu,arena.mode,d.encounter.id,d.patterns.rng.seed,
		d.ticks,press,forward,d.hp,d.bhp,d.phase,d.move,d.state,d.action,events,d.outcome]))
	if checking: await process_frame
	else: await RenderingServer.frame_post_draw
	if draws and active:
		if "totality" in events.split("+"): impact_frame = frame
		var before_hit:bool = d.action=="totality" and d.age==d.ATTACKS.totality[0]-1
		var elapsed := frame-impact_frame
		if before_hit or elapsed in [0,1,5,10,16,24]:
			if arena.mode=="pause":
				printerr("Pause covered Q still at frame ",frame)
				failed = true
				return
			var file := trace.get_path().get_base_dir().path_join("%05d.png"%frame)
			draws.store_csv_line(PackedStringArray([frame,d.encounter.id,d.ticks,-1 if before_hit else elapsed,
				int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))]))
			if root.get_texture().get_image().save_png(file)!=OK: failed = true

func hold(count:int,menu:=""):
	for i in count:
		if failed: return
		await capture(menu if i==0 else "")

func fight(retry:bool,miss:bool):
	var id:String = arena.duel.encounter.id
	if not arena.profile.unlocked(id):
		failed = true
		return
	if retry:
		seed(SEED)
		arena.handle(KEY_R)
	else:
		arena.launch(false,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d = arena.duel
	if arena.mode!="play" or d.ticks!=0:
		failed = true
		return
	var start := frame+1
	var hurt := false
	while d.outcome=="" and not failed:
		var t:int = d.ticks+1
		var forward:bool = d.ground(d.hero).distance_to(d.boss)>1.75
		var press := Driver.command(d)
		if miss:
			# The same opening as the winning input. Deliberately parry early.
			press = "parry" if t==88 else ""
			if t>120 and t%72==30: press = "light"
		await capture(("R" if retry else "Enter") if t==1 else "",press,forward)
		if miss and d.hp<100 and d.parries==0: hurt = true
	if miss:
		if not hurt or d.outcome!="lost": failed = true
	elif d.outcome!="won" or d.phase!=2: failed = true
	print("TAKE ",id," seed=",d.patterns.rng.seed," frames=",start,"-",frame,
		" ticks=",d.ticks," result=",d.outcome," parries=",d.parries)
	await hold(100)
	if arena.mode!="result" or arena.save_error: failed = true

func record(folder:String):
	trace = FileAccess.open(folder+"inputs.csv",FileAccess.WRITE)
	if not trace:
		quit(3)
		return
	trace.store_line("frame,menu,mode,boss,seed,tick,press,forward,hp,bhp,phase,move,state,action,events,outcome")
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = folder+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	if preset!="":
		draws = FileAccess.open(folder+"draw.csv",FileAccess.WRITE)
		if not draws:
			quit(3)
			return
		draws.store_line("frame,boss,tick,offset,draws,primitives")
		arena.profile.fields.low = preset=="low"
		arena.profile.fields.reduced = preset=="reduced"
		arena.settings()
	await hold(45)
	await fight(false,true)
	if not failed: await fight(true,false)
	for key in [KEY_2,KEY_3]:
		if failed: break
		arena.handle(KEY_M)
		await hold(36,"M")
		arena.handle(key)
		await hold(45,"2" if key==KEY_2 else "3")
		await fight(false,false)
	if not failed:
		arena.handle(KEY_M)
		await hold(90,"M")
	if arena.profile.cleared()!=3 or frame<60*180 or trace.get_error()!=OK: failed = true
	if draws:
		if draws.get_error()!=OK: failed = true
		draws.close()
	trace.close()
	print("CONTINUOUS frames=",frame," resumes=",resumes," headless=",checking," failed=",failed)
	arena.sound.silence()
	arena.queue_free()
	await process_frame
	# In fixed-rate still runs, give the audio thread time to release its voices.
	if preset!="": await create_timer(2.0).timeout
	quit(1 if failed else 0)
