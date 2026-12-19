extends "res://art_source/furnace_review.gd"

# Native gameplay camera, HUD and 60 Hz input. No changes to positions or combat state.
const CONTACTS = {
	"knight":[109,136,480,929,2200,4266],
	"dragon":[163,190,530,1045,2279,4462],
	"empress":[144,171,510,997,2693,5507]
}
const DETAILS = {
	"knight":[1,65,95,103,114,119,125,143,153,166,498,536,914,924,940,958,2236],
	"dragon":[1,88,132,158,180,198,320,496,526,544,567,1038,1063,2312],
	"empress":[1,75,112,137,152,184,486,535,982,992,1014,2728]
}
var forward_input:bool

func run(fight:bool):
	var args := OS.get_cmdline_user_args()
	var id:String = args[1]
	preset = args[2]
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = path+"isolated.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	if id!="knight": arena.profile.fields.normal = 4266
	if id=="empress": arena.profile.record("dragon",false,4462)
	arena.profile.fields.low = preset=="low"
	arena.profile.fields.reduced = preset=="reduced"
	arena.settings()
	arena.select_encounter({"knight":Duel.KNIGHT,"dragon":Duel.DRAGON,"empress":Duel.EMPRESS}[id])
	trace = FileAccess.open(path+"trace.csv",FileAccess.WRITE)
	var cost := FileAccess.open(path+"draw.csv",FileAccess.WRITE)
	if not trace or not cost:
		quit(2)
		return
	trace.store_line("tick,phase,move,state,left,action,age,press,forward,hero,boss,hp,bhp,freeze,events,warning,camera,fov")
	cost.store_line("tick,draws,primitives")
	var marks:Array = DETAILS[id].duplicate()
	for contact in CONTACTS[id]:
		for offset in [-1,0,1]: marks.append(contact+offset)
	arena.launch(false,SEED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	var limit:int = CONTACTS[id].back() if fight else CONTACTS[id][3]+32
	if args.has("short"): limit = CONTACTS[id][1]+38
	var stagger := -1
	while d.outcome=="" and d.ticks<limit and not faults:
		var command := Driver.command(d)
		# Ending clears held keys during drive(). Keep the input sent to that tick.
		forward_input = d.ground(d.hero).distance_to(d.boss)>1.75
		await advance(command,forward_input)
		var tick := d.ticks
		if d.phase==2 and d.state=="break" and stagger==-1:
			stagger = tick
			marks.append_array([tick,tick+16,tick+44])
		cost.store_csv_line(PackedStringArray([tick,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))]))
		if tick in marks:
			verify(arena.mode!="pause","pause obscured a marked frame")
			shot(str(tick))
	if fight:
		verify(d.ticks==limit and d.phase==2 and d.outcome=="won","both phases and victory")
		for i in range(1,91):
			arena._physics_process(1.0/60)
			await RenderingServer.frame_post_draw
			if i in [1,24,75]: shot(str(limit+i))
		verify(arena.mode=="result","results")
	trace.close()
	cost.close()
	print("CINEMA ",id," ",preset," seed=",SEED," tick=",d.ticks," hp=",d.hp," resumes=",resumes," faults=",faults)
	arena.sound.silence()
	arena.queue_free()
	await process_frame
	# With VSync disabled a fixed tick can take much less than 1/60 s.
	# Allow pending audio buffers to drain after the last captured frame.
	await create_timer(2.0 if args.has("drain") else 0.35).timeout
	quit(1 if faults else 0)

func log_tick(d:Duel,t:int,press:String):
	var events := "+".join(d.events.map(func(e): return e.id))
	trace.store_csv_line(PackedStringArray([t,d.phase,d.move,d.state,d.left,d.action,d.age,press,
		forward_input,d.hero,d.boss,d.hp,d.bhp,d.freeze,events,
		arena.fx.warning.visible,arena.cam.transform,arena.cam.fov]))
