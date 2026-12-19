extends "res://art_source/furnace_review.gd"

# Compare gameplay ticks separately from the staged HUD poses. Never use the player's save.
var args := OS.get_cmdline_user_args()

func run(_fight:bool):
	trace = FileAccess.open(path+"trace.csv",FileAccess.WRITE)
	if not trace:
		quit(2)
		return
	trace.store_line("case,boss,tick,action,age,state,hp,bhp,phase,move,left,press,echoes,outcome")
	await open_arena()
	verify(arena.profile.cleared()==0 and arena.profile.selected==0,"fresh")
	if args.has("movie"):
		await movie()
		trace.close()
		print("MOVIE faults=",faults," resumes=",resumes," window=",root.size)
		await close_arena()
		quit(1 if faults else 0)
		return
	if args.has("reduced"):
		tap(KEY_F1)
		tap(KEY_F3)
		tap(KEY_F4)
		verify(arena.fx.reduced and not arena.sound.enabled and arena.profile.fields.low,"F1 F3 F4")
	await snap("lobby")
	if args.has("lesson"):
		tap(KEY_C)
		await snap("controls")
		tap(KEY_F6)
		await snap("settings")
		tap(KEY_TAB)
		await snap("audio")
		tap(KEY_ESCAPE)
	tap(KEY_2)
	tap(KEY_ENTER)
	verify(arena.mode=="title","dragon locked")
	await snap("locked")
	tap(KEY_1)
	tap(KEY_V)
	tap(KEY_DOWN)
	await snap("drill")
	tap(KEY_ENTER)
	verify(arena.duel.drill=="cleave" and arena.duel.training,"practice")
	await practice_loop()
	await poses()
	if args.has("progress"):
		await campaign()
	if args.has("lesson"):
		await guided()
	trace.close()
	print("JOURNEY faults=",faults," resumes=",resumes," window=",root.size)
	await close_arena()
	quit(1 if faults else 0)

func open_arena():
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = path+"new.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	for i in 4: await RenderingServer.frame_post_draw

func close_arena():
	arena.sound.silence()
	await create_timer(0.35).timeout
	arena.queue_free()
	await process_frame

func tap(key:int):
	var event := InputEventKey.new()
	event.keycode = key
	arena.focused = true
	for edge in [true,false]:
		event.pressed = edge
		arena._input(event)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func snap(label:String):
	arena.hud.queue_redraw()
	for i in 2: await RenderingServer.frame_post_draw
	shot(label)

func show_menu(frames:int):
	for i in frames:
		arena._physics_process(1.0/60)
		await RenderingServer.frame_post_draw

# A native 60 Hz take with default bindings, then a muted, reduced-FX retry.
func movie():
	await show_menu(90)
	tap(KEY_H)
	for run_id in 2:
		if run_id:
			tap(KEY_F1)
			tap(KEY_F3)
			tap(KEY_R)
		var d:Duel = arena.duel
		for t in range(1,211):
			if t==100: tap(KEY_F)
			if t==112: tap(KEY_J)
			if t==138: tap(KEY_E)
			tick("take-"+str(run_id))
			await RenderingServer.frame_post_draw
		verify(arena.hud.returned and d.parries==1 and d.landed==2,"movie lesson")
		verify(arena.fx.reduced==bool(run_id) and arena.sound.enabled!=bool(run_id),"movie preset")
		tap(KEY_ESCAPE)
		await show_menu(65)
	tap(KEY_M)
	tap(KEY_ENTER)
	for t in 125:
		tick("ranked")
		await RenderingServer.frame_post_draw
	verify(not arena.hud.lesson and not arena.duel.training and arena.profile.cleared()==0,"movie skip")

func tick(label:String,command:="",forward:=false):
	if arena.mode=="pause":
		resumes += 1
		tap(KEY_ESCAPE)
	var d:Duel = arena.duel
	arena.controls.held_keys[KEY_W] = forward
	if command!="": arena.controls.press(command)
	var pressed:String = arena.controls.latest()
	arena._physics_process(1.0/60)
	trace.store_csv_line(PackedStringArray([label,d.encounter.id,d.ticks,d.action,d.age,d.state,d.hp,d.bhp,
		d.phase,d.move,d.left,pressed,d.echoes,d.outcome]))

func lobby():
	if arena.mode=="play": tap(KEY_ESCAPE)
	tap(KEY_M)
	verify(arena.mode=="title","return")

func practice_loop():
	var d:Duel = arena.duel
	for i in 160:
		tick("drill","parry" if i==99 else ("echo" if i==127 else ""))
		if i in [94,103,122,134]: await snap("drill-"+str(i+1))
	verify(d.parries==1 and d.echoes.is_empty() and d.bhp<d.MAX_BOSS,"earned and spent")
	tap(KEY_R)
	verify(arena.duel.drill=="cleave" and arena.duel.ticks==0,"retry")
	lobby()
	verify(arena.profile.cleared()==0,"no training reward")

func poses():
	arena.launch(true,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	d.begin("recover",120)
	d.echoes.assign(["fall","lance","ring"])
	tick("filled")
	await snap("filled")
	d.oldest_first = true
	d.counter = 14
	await snap("oldest")
	arena.launch(true,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	d = arena.duel
	verify(d.equip([0,0,0,7,0]) and d.echo_cap()==2,"Vành mỏng")
	d.oldest_first = true
	d.echoes.assign(["cleave","ring"])
	d.counter = 0
	arena.hud.pad_hints = true
	await snap("two")
	lobby()

func campaign():
	tap(KEY_ENTER)
	verify(arena.mode=="play" and not arena.duel.training,"skip")
	arena.duel.patterns.rng.seed = SEED
	var d:Duel = arena.duel
	while d.outcome=="" and d.ticks<3500:
		tick("loss")
		if d.hits==1 and d.freeze==4: await snap("damage")
	verify(d.outcome=="lost" and arena.profile.cleared()==0,"loss")
	await result("loss")
	if args.has("lesson"):
		tap(KEY_V)
		verify(arena.practice.visible and arena.practice.choices[arena.practice.row]==d.last_hit,"loss drill")
		await snap("loss-drill")
		tap(KEY_ESCAPE)
	tap(KEY_R)
	verify(arena.mode=="play" and arena.duel.ticks==0 and arena.duel.hits==0,"ranked retry")
	for i in 3:
		if i>0:
			tap(KEY_2 if i==1 else KEY_3)
			tap(KEY_ENTER)
		d = arena.duel
		d.patterns.rng.seed = SEED
		while d.outcome=="" and d.ticks<9000 and faults==0:
			tick("win",Driver.command(d),d.ground(d.hero).distance_to(d.boss)>1.75)
			if d.ticks%120==0: await RenderingServer.frame_post_draw
		print("MATCH ",d.encounter.id," result=",d.outcome," ticks=",d.ticks," hp=",d.hp)
		verify(d.outcome=="won" and d.phase==2 and arena.profile.cleared()==i+1,"victory")
		if faults: return
		await result("reward-"+d.encounter.id)
		lobby()
		await snap("lobby-"+d.encounter.id)
	for key in [KEY_B,KEY_DOWN,KEY_RIGHT,KEY_TAB,KEY_UP,KEY_RIGHT,KEY_F]:
		tap(key)
	await snap("kits")
	tap(KEY_ENTER)
	var expected := [[0,1,0,0,0],[1,0,0,0,0]]
	verify(arena.profile.kits==expected and arena.profile.oldest==[false,true],"save kits")
	await close_arena()
	await open_arena()
	verify(arena.profile.cleared()==3 and arena.profile.kits==expected and arena.profile.selected==1 and arena.profile.oldest==[false,true],"reload")
	await snap("reload")
	tap(KEY_T)
	verify(arena.duel.weapon==1 and arena.duel.oldest_first,"selected")
	lobby()

func result(label:String):
	for i in 56: arena._physics_process(1.0/60)
	verify(arena.mode=="result",label)
	await snap(label)

func guided():
	tap(KEY_1)
	var cleared:int = arena.profile.cleared()
	tap(KEY_H)
	verify(arena.hud.lesson and arena.duel.drill=="cleave","opt in")
	tap(KEY_ESCAPE)
	await snap("leave")
	tap(KEY_C)
	tap(KEY_F6)
	await snap("pause-settings")
	tap(KEY_ESCAPE)
	tap(KEY_M)
	verify(not arena.hud.lesson and arena.mode=="title","skip")
	for key in [KEY_C,KEY_DOWN,KEY_DOWN,KEY_DOWN,KEY_DOWN,KEY_ENTER,KEY_P,KEY_DOWN,KEY_ENTER,KEY_O,KEY_ESCAPE]:
		tap(key)
	verify(arena.hud.button("parry")=="P" and arena.hud.button("echo")=="O","remapped")
	tap(KEY_H)
	var d:Duel = arena.duel
	for t in range(1,161):
		if t==100: tap(KEY_P)
		if t==112: tap(KEY_J)
		if t==138: tap(KEY_O)
		tick("lesson")
		if t==117: verify(d.action=="counter" and d.echoes==["cleave"],"J kept the seal")
		if t in [48,93,98,104,117,135,142,151]: await snap("learn-"+str(t))
	verify(d.parries==1 and d.echoes.is_empty() and arena.hud.returned,"returned")
	tap(KEY_R)
	verify(arena.hud.lesson and not arena.hud.returned and arena.profile.cleared()==cleared,"retry lesson")
	lobby()
	tap(KEY_ENTER)
	verify(not arena.hud.lesson and not arena.duel.training and arena.duel.drill=="","normal entry")
	lobby()
	if cleared<2: return
	tap(KEY_2)
	tap(KEY_T)
	d = arena.duel
	d.telegraph("breath")
	d.begin("recover",60)
	d.furnace.burning = 37
	tick("lava")
	verify(arena.hud.damage_source=="lava" and d.hp==91,"lava")
	await snap("lava")
	lobby()
	tap(KEY_3)
	tap(KEY_T)
	d = arena.duel
	d.echoes.assign(["breath","frost","snow"])
	await snap("mist")
