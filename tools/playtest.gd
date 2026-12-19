extends SceneTree

# A child observes the arena after its physics step, including the last tick of a match.
class Trace extends Node:
	var duel
	var match_id := 0
	var tick := 0
	var mode := ""
	var locked := true
	var last_action := ""
	var last_contact := "—"
	var devices := {}

	func _ready():
		print("P01 pads=",Input.get_connected_joypads().size()," viewport=",get_viewport().size)
		Input.joy_connection_changed.connect(connection)

	func connection(_device:int,connected:bool):
		print("P01 connected=",connected," pads=",Input.get_connected_joypads().size())

	# A command and a rematch can both arrive before the first physics tick.
	func track_match(d):
		if d==duel: return
		duel = d
		match_id += 1
		tick = 0
		locked = d.locked
		last_action = ""
		last_contact = "—"
		print("P01 match=",match_id," training=",d.training," assist=",d.assist," seed=",d.patterns.rng.seed)
		if d.drill!="": print("P01 drill=",d.drill," match=",match_id," encounter=",d.encounter.id)

	func _input(event):
		var arena = get_parent()
		if arena.menu.visible or arena.practice.visible: return
		var device := ""
		if event is InputEventKey and event.pressed and not event.echo: device = "keyboard"
		elif event is InputEventMouseButton and event.pressed: device = "mouse"
		elif event is InputEventJoypadButton and event.pressed: device = "pad"
		if (device=="keyboard" and event.keycode==KEY_F6) or (
				device=="pad" and event.button_index==JOY_BUTTON_LEFT_STICK):
			# A review shortcut must not switch Arena's input hints or claim a second pad.
			get_viewport().set_input_as_handled()
			if arena.focused and arena.mode!="title": mark(arena,"F6" if device=="keyboard" else "L3")
			return
		if arena.mode!="play": return
		if device!="" and not devices.has(device):
			devices[device] = true
			print("P01 input=",device)
		if not arena.focused: return
		if device=="": return
		var command:String = arena.controls.action_for(event,arena.duel.skills.active)
		if command not in ["echo","parry","dash","jump","skill1","skill2"]: return
		var d = arena.duel
		track_match(d)
		if command in ["skill1","skill2"]:
			print("P01 skill_press device=",device," match=",match_id," after_tick=",d.ticks,
				" slot=",command," skill=",d.skills.active[0 if command=="skill1" else 1])
			return
		if command=="echo":
			print("P01 echo_press device=",device," match=",match_id," after_tick=",d.ticks,
				" action=",d.action," age=",d.age," freeze=",d.freeze," state=",d.state," seals=",d.echoes.size())
			return
		var cooldown:int = d.parry_cd if command=="parry" else d.dash_cd if command=="dash" else 0
		print("P01 defense_press device=",device," match=",match_id," after_tick=",d.ticks," command=",command,
			" action=",d.action," age=",d.age," freeze=",d.freeze," cooldown=",cooldown,
			" state=",d.state," boss=",d.move," left=",d.left if d.state=="wind" else 0)

	func mark(arena,key:String):
		var d = arena.duel
		track_match(d)
		var wind:String = d.moves[d.move].title if d.state=="wind" and d.outcome=="" else "—"
		print("P01 mark match=",match_id," tick=",d.ticks," key=",key," mode=",arena.mode,
			" wind=",wind," contact=",last_contact)

	func _physics_process(_dt):
		var arena = get_parent()
		var d = arena.duel
		if arena.mode!=mode:
			mode = arena.mode
			print("P01 mode=",mode," tick=",d.ticks)
		if mode=="title": return
		track_match(d)
		if tick==d.ticks: return
		tick = d.ticks
		if locked!=d.locked:
			locked = d.locked
			print("P01 tick=",tick," locked=",locked)
		# A hit can replace the action on its first tick. Dash and jump already emit events.
		var action:String = d.action
		for e in d.events:
			if e.id=="hurt": action = e.action
			if e.id in ["strike","quake"]: last_contact = "%s (tick %d)" % [d.moves[d.move].title,tick]
		if action=="parry" and last_action!="parry":
			print("P01 parry_start match=",match_id," tick=",tick)
		if action=="echo" and last_action!="echo":
			print("P01 echo_start match=",match_id," tick=",tick," seal=",d.held_echo," seals=",d.echoes.size())
		last_action = d.action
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
	# E during a counter expires. RB after recovery must spend the same seal once.
	var d = arena.duel
	d.move = "ring"
	d.collect()
	arena.handle(KEY_J)
	await physics_frame
	var key := InputEventKey.new()
	key.keycode = KEY_E
	key.pressed = true
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	for i in 20: await physics_frame
	ok = ok and d.action=="idle" and d.echoes.size()==1 and d.queued==""
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_RIGHT_SHOULDER
	pad.pressed = true
	Input.parse_input_event(pad)
	Input.flush_buffered_events()
	for i in 6: await physics_frame
	ok = ok and d.echoes.is_empty() and d.held_echo=="ring" and d.landed==1
	# A buffered parry starts on the first live tick, even if a wave interrupts it.
	arena.handle(KEY_R)
	d = arena.duel
	d.hero = Vector3.BACK*2
	d.boss = Vector3.ZERO
	d.telegraph("ring")
	d.left = 1
	d.freeze = 2
	var guard := InputEventJoypadButton.new()
	guard.button_index = JOY_BUTTON_LEFT_SHOULDER
	guard.pressed = true
	Input.parse_input_event(guard)
	Input.flush_buffered_events()
	for i in 4: await physics_frame
	ok = ok and d.ticks==4 and d.hits==1 and d.parries==0 and d.action=="hurt"
	key.keycode = KEY_F6
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	ok = ok and arena.hud.pad_hints
	arena.handle(KEY_ESCAPE)
	pad.button_index = JOY_BUTTON_LEFT_STICK
	Input.parse_input_event(pad)
	Input.flush_buffered_events()
	ok = ok and arena.mode=="pause" and d.ticks==4
	arena.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	if ok: print("P01 smoke OK")
	quit(0 if ok else 1)
