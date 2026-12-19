extends SceneTree
# Isolated practice takes. Start with a full meter so each take has the same lead-in.
const Duel = preload("res://game/core/duel.gd")
var arena
var folder:String
var preset:String
var trace:FileAccess
var faults := 0

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=2 or args[1] not in ["normal","low","reduced"] or DirAccess.dir_exists_absolute(args[0]) or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(2)
		return
	folder = args[0]+"/"
	preset = args[1]
	call_deferred("run")

func run():
	trace = FileAccess.open(folder+"arts.csv",FileAccess.WRITE)
	if not trace:
		quit(2)
		return
	trace.store_line("boss,weapon,art,tick,action,age,hp,bhp,energy,events,fov,offset,draws")
	arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = folder+"review.cfg"
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process_input(false)
	arena.select_pad(-1)
	arena.profile.fields.normal = 4266
	arena.profile.record("dragon",false,4462)
	arena.profile.fields.low = preset=="low"
	arena.profile.fields.reduced = preset=="reduced"
	arena.settings()
	for i in 3:
		var spec = [Duel.KNIGHT,Duel.DRAGON,Duel.EMPRESS][i]
		for weapon in 2:
			var id:String = ["comet","tide","totality"][(i+weapon)%3]
			await take(spec,weapon,id)
	if trace.get_error()!=OK: faults += 1
	trace.close()
	arena.sound.silence()
	arena.queue_free()
	await process_frame
	print("ARTS_REVIEW ",preset," faults=",faults)
	quit(1 if faults else 0)

func take(spec,weapon:int,id:String):
	arena.select_encounter(spec)
	arena.profile.kits[0][0] = weapon
	arena.launch(true,2088)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var d:Duel = arena.duel
	d.energy = 100
	d.left = 94
	d.duration = 94
	var contact := 0
	var label := str(spec.id)+"-"+str(weapon)+"-"+id
	for tick in range(1,121):
		if arena.mode=="pause":
			arena.handle(KEY_ESCAPE)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		arena.controls.held_keys[KEY_W] = tick<17
		arena.controls.held_keys[KEY_F] = tick>=19 and tick<=39 and id!="totality"
		if tick==19 and id!="totality": arena.controls.press("parry")
		if tick==39: arena.controls.press({"comet":"light","tide":"heavy","totality":"totality"}[id])
		arena._physics_process(1.0/60)
		await RenderingServer.frame_post_draw
		if d.ticks!=tick or d.weapon!=weapon: faults += 1
		var events := "+".join(d.events.map(func(e):return e.id))
		if "hit" in events:
			if contact!=0 or d.action!=id: faults += 1
			contact = tick
		trace.store_csv_line(PackedStringArray([spec.id,weapon,id,tick,d.action,d.age,d.hp,d.bhp,d.energy,
			events,arena.cam.fov,arena.cam.framing.x,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))]))
		if tick in [2,36,42,80,119] or (contact>0 and tick-contact in [0,4,11,21]) or tick==37+d.attack_data(id)[0]:
			if arena.mode!="play" or root.get_texture().get_image().save_png(folder+label+"-"+str(tick)+".png")!=OK:
				faults += 1
	if contact!=38+d.attack_data(id)[0]: faults += 1
	print(label," contact=",contact," energy=",d.energy," remaining=",d.bhp)
