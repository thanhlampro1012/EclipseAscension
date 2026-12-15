extends SceneTree

# A child observes the arena after its physics step, including the last tick of a match.
class Trace extends Node:
	var duel
	var match_id := 0
	var tick := 0
	var mode := ""
	var locked := true
	var devices := {}

	func _ready():
		print("P01 pads=",Input.get_connected_joypads().size()," viewport=",get_viewport().size)
		Input.joy_connection_changed.connect(connection)

	func connection(_device:int,connected:bool):
		print("P01 connected=",connected," pads=",Input.get_connected_joypads().size())

	func _input(event):
		if get_parent().mode!="play": return
		var device := ""
		if event is InputEventKey and event.pressed and not event.echo: device = "keyboard"
		elif event is InputEventMouseButton and event.pressed: device = "mouse"
		elif event is InputEventJoypadButton and event.pressed: device = "pad"
		if device!="" and not devices.has(device):
			devices[device] = true
			print("P01 input=",device)

	func _physics_process(_dt):
		var arena = get_parent()
		var d = arena.duel
		if arena.mode!=mode:
			mode = arena.mode
			print("P01 mode=",mode," tick=",d.ticks)
		if mode=="title": return
		if d!=duel:
			duel = d
			match_id += 1
			tick = 0
			locked = d.locked
			print("P01 match=",match_id," training=",d.training," assist=",d.assist," seed=",d.patterns.rng.seed)
		if tick==d.ticks: return
		tick = d.ticks
		if locked!=d.locked:
			locked = d.locked
			print("P01 tick=",tick," locked=",locked)
		for e in d.events:
			print("P01 tick=",tick," event=",e.id," action=",e.action," boss=",d.move,
				" phase=",d.phase," seals=",d.echoes.size()," hp=",d.hp," bhp=",d.bhp," ",e.text)
		if d.outcome!="":
			print("P01 result=",d.outcome," match=",match_id," tick=",tick," landed=",d.landed,
				" received=",d.hits," parries=",d.parries," dodges=",d.dodges,
				" rescue_tick=",d.rescue_tick," rescue_move=",d.rescue_move)

func _initialize():
	call_deferred("start")

func start():
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("Dùng python tools/playtest.py")
		quit(2)
		return
	var arena = load("res://game/arena.tscn").instantiate()
	arena.profile.path = args[0]+"/profile.cfg"
	root.add_child(arena)
	var trace := Trace.new()
	arena.add_child(trace)
	if not args.has("--smoke"): return
	arena.handle(KEY_F1)
	arena.handle(KEY_T)
	arena.handle(KEY_SPACE)
	await physics_frame
	await physics_frame
	arena.handle(KEY_ESCAPE)
	var before:int = trace.tick
	await physics_frame
	await physics_frame
	var ok:bool = before>0 and trace.tick==before and trace.mode=="pause" and not arena.save_error
	arena.handle(KEY_R)
	await physics_frame
	ok = ok and trace.match_id==2 and trace.tick==1 and trace.mode=="play"
	arena.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	if ok: print("P01 smoke OK")
	quit(0 if ok else 1)
