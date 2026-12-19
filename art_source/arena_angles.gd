extends "res://art_source/furnace_review.gd"

# Render only the two boundary frames. Exercise the natural link into Return.
func run(_fight:bool):
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = path+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	arena.profile.fields.normal = 4266
	arena.profile.record("dragon",false,4462)
	arena.profile.fields.low = true
	arena.settings()
	preset = "low"
	trace = FileAccess.open(path+"contacts.csv",FileAccess.WRITE)
	if not trace:
		quit(2)
		return
	trace.store_line("boss,phase,weapon,assist,move,warning,tick,events")
	var count := 0
	for encounter in [Duel.KNIGHT,Duel.DRAGON,Duel.EMPRESS]:
		arena.select_encounter(encounter)
		for phase in [1,2]:
			for weapon in 2:
				for guide in [false,true]:
					for move in arena.duel.moves:
						if move=="return" or (move=="twin" and phase==1): continue
						count += await pair(move,phase,weapon,guide)
	trace.close()
	verify(count==88,"expected 22 phase and move pairs across four loadouts")
	print("ANGLES contacts=",count," faults=",faults," resumes=",resumes)
	arena.sound.silence()
	arena.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	quit(1 if faults else 0)

# A focus loss can arrive during frame_post_draw. Never advance a contact
# until the warning was captured without a pause overlay at the same tick.
func capture_play(name:String) -> bool:
	var tick:int = arena.duel.ticks
	if name=="p2-w0-a0-twin-warn" and OS.get_cmdline_user_args().has("probe") and arena.mode=="play":
		arena.handle(KEY_ESCAPE)
	for attempt in 3:
		await RenderingServer.frame_post_draw
		if arena.mode=="play" and arena.duel.ticks==tick:
			shot(name)
			return true
		if arena.mode!="pause": break
		resumes += 1
		print("REJECT pause ",name," tick=",tick," attempt=",attempt+1)
		shot("pause-"+str(attempt+1)+"-"+name)
		arena.handle(KEY_ESCAPE)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	verify(false,name+" capture")
	return false

func pair(move:String,phase:int,weapon:int,guide:bool) -> int:
	arena.time = 0
	arena.profile.fields.assist = guide
	arena.profile.kits[0] = [weapon,0,0,0,0]
	arena.launch(true,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	d.phase = phase
	if phase==2: d.bhp = 400
	var angle := (phase-1)*4+weapon*2+int(guide)
	var axis := Vector3.BACK.rotated(Vector3.UP,angle*PI/4.0+0.17)
	var gap := 2.62
	if move in ["lance","swoop"]: gap = 11.0
	if move in ["breath","landing","prism","fall"]: gap = 6.0
	d.hero = axis*(gap*0.5)
	d.boss = -d.hero
	d.facing = -axis
	d.telegraph(move)
	arena.refresh(0,true)
	var count := 0
	var name := "p%d-w%d-a%d-"%[phase,weapon,int(guide)]
	for step in 220:
		if arena.mode=="pause": arena.handle(KEY_ESCAPE)
		var last := d.state=="wind" and d.left==1 and d.freeze==0
		var duration := d.duration
		if last:
			if not await capture_play(name+d.move+"-warn"): return count
			verify(d.duration==d.moves[d.move].warning_ticks(guide) and d.weapon==weapon,name+d.move+" timing")
			verify(arena.fx.warning.visible if d.move!="prism" else arena.stage.hall.ice.get_shader_parameter("tracing"),name+d.move+" warning")
		arena._physics_process(1.0/60)
		if not last: continue
		if not await capture_play(name+d.move+"-hit"): return count
		var events := "+".join(d.events.map(func(e): return e.id))
		trace.store_csv_line(PackedStringArray([d.encounter.id,phase,weapon,guide,d.move,duration,d.ticks,events]))
		verify(d.state in ["recover","link"] and not arena.fx.warning.visible and events.split("+").has(d.moves[d.move].contact_cue()),name+d.move+" contact")
		count += 1
		if d.state!="link": break
	verify(count==(2 if move=="twin" else 1),name+move+" complete")
	return count
