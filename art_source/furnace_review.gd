extends SceneTree
# Pass a fresh output folder. Use "fight" for the dragon or "fight knight" for the first arena.
const Duel = preload("res://game/core/duel.gd")
const Driver = preload("res://tests/dragon_replay.gd")
const SEED := 2088
const SHOTS := [1,53,84,97,98,102,108,122,126,127,135,160,173,178]
var arena
var trace:FileAccess
var path:String
var preset := "normal"
var faults := 0
var resumes := 0

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK or DisplayServer.get_name()=="headless":
		quit(2)
		return
	path = args[0]+"/"
	call_deferred("run",args.has("fight"))

func verify(ok:bool,reason:String):
	if ok: return
	faults += 1
	if faults<6: printerr("FAIL ",reason," tick=",arena.duel.ticks)

func run(fight:bool):
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = path+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	if fight and OS.get_cmdline_user_args().has("knight"):
		arena.select_encounter(Duel.KNIGHT)
	else:
		arena.profile.fields.normal = 4266
		arena.select_encounter(Duel.DRAGON)
	trace = FileAccess.open(path+"trace.csv",FileAccess.WRITE)
	if not trace:
		quit(2)
		return
	trace.store_line("preset,phase,move,tick,press,hero,boss,state,left,action,hp,bhp,freeze,events,sectors,burning,cool,warning,camera")
	if fight:
		await full_fight()
	else:
		for quality in ["normal","reduced","low"]:
			preset = quality
			arena.profile.fields.low = preset=="low"
			arena.profile.fields.reduced = preset=="reduced"
			arena.settings()
			for phase in [1,2]: await pour(phase)
			await charge()
	trace.close()
	arena.sound.silence()
	print("FURNACE resumes=",resumes," faults=",faults)
	arena.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	quit(1 if faults else 0)

func setup(phase:int,move:String) -> Duel:
	arena.time = 0
	arena.launch(true,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	d.phase = phase
	if phase==2: d.bhp = 495
	d.hero = Vector3.BACK*(6.0 if move=="breath" else 5.5)
	d.boss = Vector3.ZERO if move=="breath" else -d.hero
	d.telegraph(move)
	arena.refresh(0,true)
	arena.sound.play("warn",move)
	return d

func advance(press:String,forward:=false):
	if arena.mode=="pause":
		resumes += 1
		print("RESUME before tick ",arena.duel.ticks+1)
		arena.handle(KEY_ESCAPE)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	var t := d.ticks+1
	# Resuming clears held keys. Apply this tick's movement only after the reset.
	arena.controls.held_keys[KEY_W] = forward
	if press!="": arena.controls.press(press)
	arena._physics_process(1.0/60)
	verify(d.ticks==t,"tick")
	log_tick(d,t,press)
	await RenderingServer.frame_post_draw

func log_tick(d:Duel,t:int,press:String):
	var f = d.furnace
	var events := "+".join(d.events.map(func(e): return e.id))
	trace.store_csv_line(PackedStringArray([preset,d.phase,d.move,t,press,d.hero,d.boss,d.state,d.left,
		d.action,d.hp,d.bhp,d.freeze,events,f.sectors if f else "",f.burning if f else "",f.cool if f else "",
		arena.fx.warning.visible,arena.cam.transform]))

func shot(name:String):
	var file := path+preset+"-"+name+".png"
	verify(root.get_texture().get_image().save_png(file)==OK,file)

func check_lane(phase:int):
	# Project two points on each side of the simulated lane edge into the unedited frame.
	var frame := root.get_texture().get_image()
	var d:Duel = arena.duel
	for side in [-1,1]:
		for delta in [-0.05,0.05]:
			var point := Vector3(side*(1.05+delta),0,6.2)
			var pos := Vector2i(arena.cam.unproject_position(point))
			var c := frame.get_pixelv(pos)
			var hot:bool = d.furnace.hot(point,d.HERO_RADIUS)
			print("LANE ",preset," phase=",phase," lateral=",point.x," pixel=",pos," color=",c.to_html(false)," hot=",hot)
			verify(hot==(delta>0) and (c.r>c.b if hot else c.b>c.r),"lane edge color "+str(point))

func pour(phase:int):
	var d := setup(phase,"breath")
	for t in range(1,179):
		await advance({95:"parry",122:"echo"}.get(t,""))
		if t in SHOTS: shot(str(phase)+"-"+str(t))
		if t==97: verify(d.furnace.sectors==phase and arena.fx.warning.visible,"wind")
		if t==98: verify(d.parries==1 and d.furnace.burning==66,"contact")
		if t==126: verify(d.furnace.cool==Vector3.ZERO,"before E")
		if t==127: verify(d.furnace.cool==Vector3.BACK and not d.furnace.hot(d.hero,d.HERO_RADIUS),"lane")
		if t==135: check_lane(phase)
	verify(d.hp==100 and d.furnace.sectors==0,"expiry")

func charge():
	var d := setup(2,"swoop")
	for t in range(1,81):
		await advance("parry" if t==59 else "")
		if t in [49,51,58,61,62,69,80]: shot("swoop-"+str(t))
	verify(d.parries==1,"swoop")

func full_fight():
	arena.launch(false,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	var probe := OS.get_cmdline_user_args().has("resume-probe")
	while d.outcome=="" and d.ticks<9000 and faults==0:
		if probe and d.ticks==2 and arena.mode=="play": arena.handle(KEY_ESCAPE)
		await advance(Driver.command(d),d.ground(d.hero).distance_to(d.boss)>1.75)
		if probe and d.ticks==3:
			verify(resumes>0 and arena.controls.held_keys.get(KEY_W,false),"held W after resume")
			print("PROBE hero=",d.hero)
			return
		if d.state=="wind" and d.left==1 or d.state=="shift" and d.left==45 or d.outcome!="":
			shot("fight-"+str(d.ticks))
	verify(d.phase==2 and d.outcome=="won","two phases")
	print("FIGHT ",d.outcome," ticks=",d.ticks," hp=",d.hp)
	if OS.get_cmdline_user_args().has("outro") and faults==0:
		await outro(d)

# Keep the original combat CSV byte-comparable. Render the uninterrupted ending separately.
func outro(d:Duel):
	var tick := d.ticks
	var record:String = arena.reward
	verify(record!="" and arena.mode=="ending","initial award")
	for i in range(1,241):
		if i==171: arena.handle(KEY_M)
		arena._physics_process(1.0/60)
		await RenderingServer.frame_post_draw
		if i in [6,18,33,49,100,231]: shot("outro-"+str(i))
		var mode := "ending" if i<50 else ("result" if i<171 else "title")
		verify(d.ticks==tick and arena.mode==mode and arena.reward==record,"outro "+str(i))
	print("OUTRO ending=50 result=121 lobby=70 reward=",record)
