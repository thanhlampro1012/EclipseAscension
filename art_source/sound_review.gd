extends "res://art_source/furnace_review.gd"

# Isolated saves and real 60 Hz contacts. Do not use the capture clock for latency.
var mix:FileAccess
var frame := 0

func run(_fight:bool):
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = path+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	if OS.get_cmdline_user_args().has("t10"):
		await contacts()
		return
	arena.profile.fields.normal = 4266
	arena.profile.record("dragon",false,4462)
	trace = FileAccess.open(path+"trace.csv",FileAccess.WRITE)
	mix = FileAccess.open(path+"mix.csv",FileAccess.WRITE)
	if not trace or not mix:
		quit(2)
		return
	trace.store_line("frame,boss,case,step,tick,press,action,age,state,left,phase,hp,bhp,freeze,events,warning,mode,hero,boss_pos")
	mix.store_line("frame,boss,case,step,voices,music_db,ambient_db,wings,duck,charge,paused,enabled")
	for spec in [Duel.KNIGHT,Duel.DRAGON,Duel.EMPRESS]:
		arena.select_encounter(spec)
		if spec==Duel.KNIGHT:
			for kind in ["parry","early","miss","break","charge","dash"]:
				await scene(kind,85)
		elif spec==Duel.DRAGON:
			await scene("lane",164)
		else:
			await scene("glass",102)
		await scene("shift",194)
	trace.close()
	mix.close()
	arena.sound.silence()
	print("SOUND frames=",frame," resumes=",resumes," faults=",faults)
	arena.queue_free()
	await process_frame
	quit(1 if faults else 0)

func scene(kind:String,frames:int):
	arena.time = 0
	arena.launch(true,SEED)
	arena.focused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	var s = arena.sound
	d.hero = Vector3.BACK*1.5
	d.boss = -d.hero
	var keys := {}
	match kind:
		"shift":
			d.bhp = d.MAX_BOSS/2+1
			d.energy = 100
			d.begin("recover",170)
			keys = {9:"totality"}
		"lane":
			d.phase = 2
			d.bhp = 495
			d.hero = Vector3.BACK*6
			d.boss = Vector3.ZERO
			d.telegraph("breath")
			keys = {95:"parry",122:"echo"}
		"glass":
			d.phase = 2
			d.bhp = 400
			d.hero = Vector3(1.1,0,-10.45)
			d.boss = Vector3(-3,0,-7.4)
			d.mirrors.cursor = 3
			d.telegraph("prism")
			keys = {17:"heavy"}
		"charge":
			d.phase = 2
			d.bhp = 420
			d.energy = 100
			d.telegraph("lance")
			keys = {1:"totality"}
		"dash":
			d.begin("recover",170)
			keys = {8:"dash"}
		_:
			d.telegraph("cleave")
			if kind=="break":
				d.stagger = 98
				keys = {50:"light"}
			elif kind=="parry": keys = {50:"parry"}
			elif kind=="early": keys = {24:"parry"}
	arena.refresh(0,true)
	for t in range(1,frames+1):
		var paused := kind=="shift" and ((t>=82 and t<103) or (t>=120 and t<148))
		if arena.mode=="pause" and not paused and t not in [103,148]:
			resumes += 1
			print("FOCUS ",kind," ",t)
		if (arena.mode=="pause")!=paused: arena.handle(KEY_ESCAPE)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		var prior:int = s.index
		if t==1 and d.state=="wind": s.play("warn",d.move)
		if kind=="shift":
			if t==121 or t==144: arena.handle(KEY_F3)
			if t==170:
				arena.launch(true,SEED)
				d = arena.duel
		var press:String = keys.get(t,"")
		arena.controls.held_keys[KEY_D] = kind=="miss" and t>=26 and t<=49
		if press!="": arena.controls.press(press)
		arena._physics_process(1.0/60)
		var events := "" if paused else "+".join(d.events.map(func(e): return e.id))
		if kind=="shift" and t==26: verify(events.contains("shift"),"phase")
		if kind=="lane" and t==127: verify(d.furnace.cool==Vector3.BACK,"cool lane")
		if kind=="glass" and t==33: verify(d.mirrors.broken[3],"pillar")
		if kind=="parry" and t==54: verify(d.parries==1,"parry")
		if kind=="miss" and t==54: verify(d.hp==100 and d.parries==0,"miss")
		if kind=="early" and t==54: verify(d.hp<100 and d.parries==0,"early")
		if kind=="break" and t==54: verify(d.state=="break","armor")
		if kind=="charge" and t==18: verify(events.contains("totality") and arena.fx.warning.visible,"lance under Q")
		var names := PackedStringArray()
		for j in posmod(s.index-prior,s.voices.size()):
			names.append(str(s.bank.find_key(s.voices[(prior+j)%s.voices.size()].stream)))
		trace.store_csv_line(PackedStringArray([frame,d.encounter.id,kind,t,d.ticks,press,d.action,d.age,d.state,d.left,
			d.phase,d.hp,d.bhp,d.freeze,events,arena.fx.warning.visible,arena.mode,d.hero,d.boss]))
		mix.store_csv_line(PackedStringArray([frame,d.encounter.id,kind,t,"+".join(names),s.music.volume_db,
			s.ambient.volume_db,s.wings,s.duck,s.charge,s.music.stream_paused,s.enabled]))
		await RenderingServer.frame_post_draw
		frame += 1

# Mirror the seven A04 T10 cases, including its eight warm-up frames.
# Keep only Combat so the PCM onset can be compared to the previous silent block.
func contacts():
	trace = FileAccess.open(path+"T10.csv",FileAccess.WRITE)
	if not trace:
		quit(2)
		return
	trace.store_line("case,tick,frame,repeat,action,age,state,left,freeze,hp,bhp,events,fx,voices")
	arena.sound.mix.levels.assign([0,100,0,0])
	arena.sound.silence()
	for i in 8: await RenderingServer.frame_post_draw
	await contact("normal",KEY_F,50,112)
	await contact("quarter",KEY_F,50,112,4)
	await contact("phase2",KEY_F,54,112)
	await contact("assist",KEY_F,54,124)
	await contact("J1",KEY_J,9,46)
	await contact("K",KEY_K,9,65)
	await contact("Q-shift",KEY_Q,9,133)
	trace.close()
	print("T10 frames=",frame," resumes=",resumes," faults=",faults)
	arena.sound.silence()
	arena.queue_free()
	await process_frame
	quit(1 if faults else 0)

func contact(label:String,key:int,press:int,length:int,hold:=1):
	arena.profile.fields.assist = label=="assist"
	arena.profile.fields.calm = true
	arena.profile.fields.reduced = label=="phase2"
	arena.profile.fields.low = label=="assist"
	arena.settings()
	arena.launch(true,2578540292)
	arena.focused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	arena.time = 0.0
	var d:Duel = arena.duel
	d.hero = Vector3.BACK*(2.0 if key==KEY_F else 1.1)
	d.boss = -d.hero
	d.facing = d.toward()
	d.phase = 2 if label in ["phase2","assist"] else 1
	if key==KEY_F: d.telegraph("cleave")
	else:
		d.begin("approach",180)
		if key==KEY_Q:
			d.energy = 100
			d.bhp = 639
	arena.refresh(0,true)
	for tick in range(1,length+1):
		# Like the A04 fixture, resume before advancing if the capture lost focus.
		if arena.mode=="pause":
			resumes += 1
			arena.change("play")
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		arena.focused = false
		if tick==press: arena.handle(key)
		var fx:int = arena.fx.cursor
		var voice:int = arena.sound.index
		arena._physics_process(1.0/60)
		verify(tick==d.ticks,"clock "+label)
		var events := d.events.map(func(e): return e.id)
		var bursts := posmod(arena.fx.cursor-fx,arena.fx.pool.size())
		var sounds := posmod(arena.sound.index-voice,arena.sound.voices.size())
		trace.store_csv_line(PackedStringArray([label,tick,frame,hold,d.action,d.age,d.state,d.left,d.freeze,d.hp,d.bhp,events,bursts,sounds]))
		for i in hold:
			await RenderingServer.frame_post_draw
			frame += 1
