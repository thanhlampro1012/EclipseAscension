extends SceneTree
# One input clock, one gap and one locked attack. Capture only after the arena
# has updated the pose, the FX pool and the real combat voice assignments.
const Duel = preload("res://game/core/duel.gd")
const CONTACT := 54
const SEED := 2088
const OUTCOMES := ["miss","hurt","parry","break"]
var arena
var faults := 0
var cases := 0
var folder := ""
var film := false
var trace:FileAccess

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()>0:
		folder = args[0]+"/"
		film = args.size()==2 and args[1]=="movie"
		if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_recursive_absolute(folder)!=OK or (film and DisplayServer.get_name()=="headless"):
			printerr("Use an empty new folder and a renderer for movie")
			quit(2)
			return
		trace = FileAccess.open(folder+"impact.csv",FileAccess.WRITE)
		if not trace:
			quit(2)
			return
		trace.store_line("preset,case,tick,action,age,state,freeze,hp,bhp,events,voices,shock,shake,fx,point,sparks,hand,tip,echo_key,echoes,music_db,seal")
	call_deferred("run")

func check(ok:bool,message:String):
	if ok: return
	faults += 1
	if faults<=10: printerr("FAIL ",message)

func run():
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = "user://impact-"+str(Time.get_ticks_usec())+".cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	entrance()
	for preset in (["normal"] if film else ["normal","reduced","low","mute","calm"]):
		var fields:Dictionary = arena.profile.fields
		fields.reduced = preset=="reduced"
		fields.low = preset=="low"
		fields.calm = preset=="calm"
		fields.sound = preset!="mute"
		arena.settings()
		for kind in OUTCOMES+["counter","echo","block"]:
			await swing(kind,preset)
		for lethal in [false,true]:
			await ultimate(lethal,preset)
	if not film:
		mirror_cut()
		armor_overlap()
	arena.sound.silence()
	if trace: trace.close()
	print("IMPACT cases=",cases," faults=",faults)
	arena.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	quit(1 if faults else 0)

func armor_overlap():
	# Force reuse of one glyph. A later ordinary break needs its full centre.
	var d := Duel.new(SEED,Duel.KNIGHT)
	d.state = "break"
	var index:int = arena.fx.cursor
	var slot = arena.fx.pool[index]
	for action in ["totality","light"]:
		arena.fx.clear_fx()
		arena.fx.cursor = index
		d.action = action
		d.effect("break",d.boss,"",d.facing)
		arena.fx.burst(d.events.back(),d)
		check(slot.ring.visible and slot.glyph.get_shader_parameter("totality_break")==(action=="totality"),
			"armor overlap after "+action)

func mirror_cut():
	var d := Duel.new(SEED,Duel.EMPRESS)
	d.effect("totality",d.boss,"",d.facing)
	for preset in [false,true]:
		arena.fx.clear_fx()
		arena.fx.reduced = preset
		var slot = arena.fx.pool[arena.fx.cursor]
		arena.fx.burst(d.events.back(),d)
		arena.fx.update_fx(1.0/60,true)
		var point:Vector3 = arena.fx.cut.global_position
		check(point.y<slot.ring.global_position.y-0.35 and slot.spray.global_position.distance_to(point)<0.001,"mirror cut stays below the crown")
		check(arena.fx.bounce.visible!=preset and arena.fx.bounce.light_energy<0.4,"no bright face reflection")
		arena.fx.update_fx(1.0)
		check(not arena.fx.cut.visible and not arena.fx.bounce.visible,"skip beyond the stroke")

func setup():
	arena.time = 0.0
	arena.launch(false,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	d.hero = Vector3.BACK*1.5
	d.boss = -d.hero
	d.telegraph("cleave")
	arena.refresh(0,true)
	arena.sound.play("warn",d.move)
	return d

func entrance():
	arena.handle(KEY_ENTER)
	check(arena.mode=="play" and arena.show_intro,"first entrance")
	step("light")
	check(not arena.show_intro and arena.duel.action=="light1","opening accepts first input")
	arena.handle(KEY_R)
	check(not arena.show_intro and arena.duel.ticks==0,"no repeat on retry")
	arena.change("title")
	arena.handle(KEY_ENTER)
	arena.handle(KEY_ENTER)
	check(not arena.show_intro and arena.mode=="play","skip without pausing")
	arena.change("title")
	arena.handle(KEY_ENTER)
	for t in 42: step("")
	check(not arena.show_intro and arena.duel.ticks==42,"automatic fade before warning")

func step(press:String):
	if arena.mode=="pause":
		print("RESUME ",arena.duel.ticks)
		arena.handle(KEY_ESCAPE)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if press!="": arena.controls.press(press)
	arena._physics_process(1.0/60)

func capture(kind:String,t:int):
	await RenderingServer.frame_post_draw
	if t in ([7,17,18,24,35] if kind in ["totality","finish"] else [54,57,60,63,66,74,80,84]):
		var file := folder+kind+"-"+str(t)+".png"
		check(root.get_texture().get_image().save_png(file)==OK,"save "+file)

func swing(kind:String,preset:String):
	cases += 1
	var d:Duel = setup()
	if kind=="break": d.stagger = 98
	var guard := kind in ["parry","counter","echo"]
	var held := 0
	var label := preset+" "+kind
	var catch := Vector3.ZERO
	for tick in range(1,97):
		var press := ""
		arena.controls.held_keys[KEY_D] = kind=="miss" and tick>=26 and tick<=49
		arena.controls.held_keys[KEY_F] = kind=="block" and tick>=38 and tick<=60
		if kind=="block" and tick==38: press = "parry"
		if tick==50:
			if guard: press = "parry"
			elif kind=="break": press = "light"
		if kind=="counter" and tick==61: press = "light"
		if kind=="echo" and tick==75: press = "echo"
		var prior:int = arena.sound.index
		if d.freeze>0 and tick<=60: held += 1
		step(press)
		check(d.ticks==tick,label+" clock")
		var ids := PackedStringArray()
		for e in d.events: ids.append(e.id)
		var voices := posmod(arena.sound.index-prior,arena.sound.voices.size())
		var fx := ""
		var point := Vector3.ZERO
		var sparks := 0
		for slot in arena.fx.pool:
			if not slot.root.visible: continue
			fx += slot.id+" "
			point = slot.root.global_position
			for bit in slot.bits:
				if bit.visible: sparks += 1
		var hand:Vector3 = arena.hero.star.joints.grip_R.global_position
		var tip:Vector3 = arena.knight.sword.to_global(Vector3.UP*1.92)
		if tick==CONTACT:
			var expected := "parry" if guard else kind
			var events:String = {"miss":"strike","hurt":"strike+hurt","block":"strike+hurt","parry":"strike+parry","break":"slash+hit+break"}[expected]
			check("+".join(ids)==events,label+" cues "+"+".join(ids))
			check(voices==(0 if preset=="mute" else ids.size()),label+" voices")
			check(fx.contains("strike")== (kind!="break"),label+" cancelled strike")
			check(sparks==ids.size()*(3 if arena.fx.reduced else 8),label+" spark count")
			check(d.hp=={"hurt":83,"block":95}.get(kind,100),label+" hp")
			if kind=="block": check(d.guard and d.echoes.is_empty() and not d.parry_open,label+" no seal")
			if kind=="break": check(d.state=="break" and d.bhp==1148,label+" break")
			if guard: check(d.echoes==["cleave"] and arena.hud.echo_key(d)=="",label+" seal")
			var kick:float = {"miss":0.0,"hurt":0.127,"block":0.046,"parry":0.086,"break":0.115}[expected]
			if preset in ["reduced","calm"]: kick = 0.0
			check(is_equal_approx(arena.cam.shake,maxf(0,kick-0.65/60)),label+" shake")
			if preset!="mute" and kind!="miss":
				check(arena.sound.voices[arena.sound.index-1].stream==arena.sound.bank[expected],label+" timbre")
			if guard: check(point.distance_to(arena.fx.seal_point(0))<0.001,label+" start on blades")
			if guard:
				var seal = arena.fx.pool.filter(func(item): return item.id=="parry" and item.root.visible).front()
				check((seal.delay>0)==(not arena.fx.reduced),label+" slow sparks")
				check(seal.spray.visible!=arena.fx.reduced and arena.fx.bounce.visible==seal.spray.visible,label+" spray budget")
				if seal.spray.visible:
					check(seal.spray.global_position.distance_to(point)<0.001 and arena.fx.bounce.global_position.distance_to(point)<0.001,label+" reflect at the crossing")
					var age:float = seal.spray.material_override.get_shader_parameter("age")
					arena.fx.reduced = true
					check(not seal.spray.visible and not arena.fx.bounce.visible and seal.ring.visible,label+" pause hides accents only")
					arena.fx.reduced = false
					check(seal.spray.visible and seal.spray.material_override.get_shader_parameter("age")==age,label+" resume at same age")
			else:
				check(not arena.fx.bounce.visible,label+" no false parry glint")
		if guard and tick==76:
			check(not arena.fx.bounce.visible and not arena.fx.pool.any(func(item): return item.spray.is_visible_in_tree()),label+" sparks spent")
		if guard and tick>=54 and tick<=60:
			check(arena.fx.seal_gem.visible==(tick>54 and not arena.fx.reduced),label+" hand transfer")
			if tick==60:
				catch = arena.fx.seal_hand
				check(catch.distance_to(hand)<0.001 and catch.distance_to(arena.fx.seal_point(6))<0.001,label+" catch")
		if guard and tick>60 and tick<75:
			check(not arena.fx.seal_gem.visible and catch==arena.fx.seal_hand,label+" fixed catch")
		if guard and tick==74 and kind!="counter": check(arena.hud.echo_key(d)=="E",label+" E ready")
		if kind=="echo" and tick==75: check(arena.hud.seal_age(d)==-1,label+" clear spent seal")
		if kind=="counter" and tick==61: check(d.action=="counter" and d.echoes.size()==1,label+" J ready")
		if kind=="counter" and tick==63: check(d.landed==1 and d.age==3,label+" counter hit")
		if kind=="echo" and tick==80: check(d.landed==1 and d.age==6,label+" echo hit")
		if trace:
			trace.store_csv_line(PackedStringArray([preset,kind,tick,d.action,d.age,d.state,d.freeze,d.hp,d.bhp,
				"+".join(ids),voices,arena.cam.shake,not arena.cam.calm and not arena.cam.reduced and arena.cam.shake>0,
				fx.strip_edges(),point,sparks,hand,tip,arena.hud.echo_key(d),d.echoes.size(),arena.sound.music.volume_db,
				arena.fx.seal_gem.global_position if arena.fx.seal_transit else ""]))
		if film: await capture(kind,tick)
	check(held==(6 if guard else {"hurt":4,"block":4,"miss":0,"break":2}.get(kind)),label+" hit stop "+str(held))
	if kind=="counter": check(d.echoes==["cleave"] and d.landed==1,label+" counter")
	if kind=="echo": check(d.echoes.is_empty() and d.landed==1,label+" echo")

func ultimate(lethal:bool,preset:String):
	cases += 1
	var kind := "finish" if lethal else "totality"
	var label := preset+" "+kind
	arena.launch(true,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	d.phase = 2
	d.energy = 100
	d.bhp = 1 if lethal else 420
	d.telegraph("lance")
	for tick in range(1,73):
		var prior:int = arena.sound.index
		step("totality" if tick==1 else "")
		if tick<18: check(arena.fx.gathering.visible and arena.fx.warning.visible,label+" charge")
		if tick==18:
			check(d.age==18 and d.freeze==5 and not arena.fx.gathering.visible,label+" contact")
			var marks:Array = arena.fx.pool.filter(func(item): return item.root.visible)
			check(marks.any(func(item): return item.id==kind),label+" mark")
			check(arena.fx.cut.visible!=lethal and arena.fx.bounce.visible!=arena.fx.reduced,label+" Q stroke and light")
			if not lethal:
				var rim = marks.filter(func(item): return item.id==kind).front().ring
				var offset:Vector3 = arena.fx.cut.global_position-rim.global_position
				check(offset.dot(d.facing)<-0.6 and arena.fx.cut.basis.is_equal_approx(rim.basis),label+" stroke in front of rim")
			check(arena.fx.warning.visible!=lethal,label+" warning")
			if lethal: check(marks.size()==1 and d.outcome=="won",label+" no double flash")
			if preset!="mute":
				check(arena.sound.index==(prior+1)%arena.sound.voices.size(),label+" one transient")
				check(arena.sound.voices[prior].stream==arena.sound.bank[kind],label+" cue")
		if tick==43: check(not arena.fx.cut.visible and not arena.fx.bounce.visible,label+" Q stroke clears")
		if preset=="mute":
			check(prior==arena.sound.index and not arena.sound.music.playing,label+" mute")
		elif tick in [7,17,18]:
			check(is_equal_approx(arena.sound.music.volume_db,-10.0),label+" music dip")
		elif not lethal and d.age==35:
			check(is_equal_approx(arena.sound.music.volume_db,-6.0),label+" music return")
		if trace and tick in [7,17,18,19,24,40]:
			var mark = arena.fx.pool.filter(func(item): return item.root.visible)
			var fx := PackedStringArray()
			for slot in mark: fx.append(slot.id)
			trace.store_csv_line(PackedStringArray([preset,kind,tick,d.action,d.age,d.state,d.freeze,d.hp,d.bhp,
				"+".join(d.events.map(func(e): return e.id)) if tick<=18 else "",posmod(arena.sound.index-prior,arena.sound.voices.size()),
				arena.cam.shake,not arena.cam.calm and not arena.cam.reduced and arena.cam.shake>0," ".join(fx),
				"","","","","",d.echoes.size(),arena.sound.music.volume_db,""]))
		if film: await capture(kind,tick)
	if lethal:
		check(arena.mode=="result",label+" result")
		arena.handle(KEY_R)
		check(not arena.show_intro and not arena.fx.seal_mark and arena.duel.ticks==0,label+" retry")
