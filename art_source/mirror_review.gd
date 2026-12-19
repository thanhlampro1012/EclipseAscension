extends "res://art_source/furnace_review.gd"

# Use the same 60 Hz driver, render barrier and isolated profile as the furnace.
func run(fight:bool):
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = path+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	arena.profile.fields.normal = 4266
	arena.profile.record("dragon",false,4462)
	arena.select_encounter(Duel.EMPRESS)
	trace = FileAccess.open(path+"trace.csv",FileAccess.WRITE)
	if not trace:
		quit(2)
		return
	trace.store_line("preset,phase,move,tick,press,hero,boss,state,left,action,hp,bhp,freeze,events,pivot,tip,return,closed,broken,mist,camera")
	if fight:
		await full_fight()
	elif OS.get_cmdline_user_args().has("turns"):
		preset = "low"
		arena.profile.fields.low = true
		arena.settings()
		for mode in ["open","seal","break"]:
			await turns(mode)
		var overlap := stage(1,"open")
		overlap.hero = Vector3.BACK*4.0
		overlap.boss = Vector3.FORWARD*2.0
		overlap.mirrors.cursor = 3
		overlap.telegraph("prism")
		arena.refresh(0,true)
		for i in 84:
			await advance("")
			if i in [70,83]: shot("overlap-"+str(i+1))
		verify(overlap.hits==1 and overlap.mirrors.reflected,"single contact on collinear paths")
	else:
		for quality in ["normal","reduced","low"]:
			preset = quality
			arena.profile.fields.low = preset=="low"
			arena.profile.fields.reduced = preset=="reduced"
			arena.settings()
			for phase in [1,2]:
				for mode in ["open","seal","break"]: await cast(phase,mode)
				for mist in [false,true]: await frost(phase,mist)
	trace.close()
	arena.sound.silence()
	print("MIRROR resumes=",resumes," faults=",faults)
	arena.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	quit(1 if faults else 0)

func log_tick(d:Duel,t:int,press:String):
	var m = d.mirrors
	var events := "+".join(d.events.map(func(e): return e.id))
	trace.store_csv_line(PackedStringArray([preset,d.phase,d.move,t,press,d.hero,d.boss,d.state,d.left,
		d.action,d.hp,d.bhp,d.freeze,events,d.end,m.tip,m.reflected,m.closed,m.broken,m.mist,arena.cam.transform]))

func stage(phase:int,mode:String) -> Duel:
	arena.time = 0
	arena.profile.kits[0] = [0,0,0,0,Duel.SkillSpec.MIST if mode=="mist" else 0]
	arena.launch(true,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	d.phase = phase
	if phase==2: d.bhp = 400
	d.boss = Vector3(-1.6,0,-1.7)
	d.hero = Vector3(1.4,0,4.6)
	d.mirrors.cursor = 3
	if mode=="seal": d.echoes.append("frost")
	if mode=="break" or OS.get_cmdline_user_args().has("turns"):
		d.hero = Vector3(1.1,0,-10.45)
		d.boss = Vector3(-3,0,-7.4)
	d.telegraph("frost" if mode in ["mist","frost"] else "prism")
	arena.refresh(0,true)
	arena.sound.play("warn",d.move)
	return d

func turns(mode:String):
	var d := stage(2,mode)
	for t in range(1,57):
		await advance({"seal":"echo","break":"heavy"}.get(mode,"") if t==17 else "")
	d.locked = false
	var stand:Dictionary = arena.stage.hall.stands[3]
	var hidden := 0
	for i in 8:
		arena.cam.yaw = i*PI/4
		arena.refresh(0,true)
		await RenderingServer.frame_post_draw
		if not stand.pane.visible: hidden += 1
		shot(mode+"-angle-"+str(i))
		verify(d.ticks==56 and d.mirrors.reflected==(mode=="open") and stand.chips.visible==(mode=="break") and stand.glyph.visible==(mode!="break"),mode+" orbit")
	print("ORBIT ",mode," hidden=",hidden)
	verify(hidden==8 if mode=="break" else hidden>0 and hidden<8,mode+" pane occlusion")

func cast(phase:int,mode:String):
	var d := stage(phase,mode)
	var name := mode+"-"+str(phase)+"-"
	var pivot := d.end
	for t in range(1,101):
		await advance({"seal":"echo","break":"heavy"}.get(mode,"") if t==17 else "")
		if t in [16,23,33,34,39,56,80,84,89,100]: shot(name+str(t))
		if t==56:
			verify(d.end==pivot and d.mirrors.reflected==(mode=="open"),name+"return")
			verify((d.mirrors.closed==3)==(mode=="seal") and d.mirrors.broken[3]==(mode=="break"),name+"mirror")
		if d.state=="recover" and d.left==d.duration:
			verify(arena.stage.hall.beams[0].visible and arena.stage.hall.beams[1].visible==(mode=="open"),name+"contact")
	verify(d.state=="recover" and d.duration==(85 if mode=="seal" else 55),name+"recovery")

func frost(phase:int,mist:bool):
	var mode := "mist" if mist else "frost"
	var d := stage(phase,mode)
	var name := mode+"-"+str(phase)+"-"
	var contact := 95 if mist else 66
	for t in range(1,contact+11):
		await advance("echo" if mist and t==7 else "")
		if t in [11,12,22,52,65,contact-1,contact,contact+10]: shot(name+str(t))
		if t==52: verify(d.mirrors.mist==mist and arena.stage.hall.prints.visible,name+"prints")
		if t==contact-1: verify(d.left==1 and d.state=="wind" and d.hp==100,name+"last warning")
		if t==contact: verify(not d.mirrors.mist and d.state=="recover" and not arena.stage.hall.prints.visible,name+"resolve")
