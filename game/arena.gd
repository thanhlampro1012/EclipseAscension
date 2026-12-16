extends Node

const Duel = preload("res://game/core/duel.gd")
const Profile = preload("res://game/core/profile.gd")
const Vessel = preload("res://game/art/vessel.gd")
const COURT = preload("res://game/art/sanctum.gd")
const Omens = preload("res://game/art/omens.gd")
const Orbit = preload("res://game/art/orbit.gd")
const Chime = preload("res://game/sound/chime.gd")
const HUD = preload("res://game/ui/hud.gd")
const KEYS = {KEY_J:"light",KEY_K:"heavy",KEY_F:"parry",KEY_SHIFT:"dash",KEY_SPACE:"jump",KEY_E:"echo",KEY_Q:"totality"}
const PAD = {JOY_BUTTON_A:"jump",JOY_BUTTON_B:"dash",JOY_BUTTON_X:"light",JOY_BUTTON_Y:"heavy",JOY_BUTTON_LEFT_SHOULDER:"parry",JOY_BUTTON_RIGHT_SHOULDER:"echo",JOY_BUTTON_DPAD_UP:"totality"}
var duel := Duel.new()
var profile := Profile.new()
var hero := Vessel.new()
var knight := Vessel.new(true)
var stage := COURT.new()
var fx := Omens.new()
var cam := Orbit.new()
var sound := Chime.new()
var hud := HUD.new()
var mode := "title"
var press := ""
var time := 0.0
var stats := false
var save_error := false
var finish_delay := 0.0
var pad_id := -1
var focused := true
var held_keys := {}
var held_guard := false
var wait_neutral := {}

func _ready():
	Input.joy_connection_changed.connect(joy_changed)
	profile.load_profile()
	for obj in [stage,hero,knight,fx,cam,sound,hud]: add_child(obj)
	cam.current = true
	hud.host = self
	hud.pad_hints = not Input.get_connected_joypads().is_empty()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings()
	refresh(0,true)

func settings():
	var f := profile.fields
	cam.calm = f.calm
	cam.reduced = f.reduced
	fx.reduced = f.reduced or f.low
	hero.reduced = fx.reduced
	knight.reduced = fx.reduced
	stage.sun.shadow_enabled = not f.low
	stage.air.glow_enabled = not f.reduced and not f.low
	stage.dust.emitting = not f.reduced and not f.low
	sound.enabled = f.sound
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED if f.low else Viewport.MSAA_4X
	get_viewport().scaling_3d_scale = 0.78 if f.low else 1.0

func change(s:String):
	mode = s
	press = ""
	duel.queued = ""
	duel.expiry = 0
	held_keys.clear()
	held_guard = false
	if s=="play" and pad_id>=0:
		wait_neutral.clear()
		for x in [JOY_AXIS_LEFT_X,JOY_AXIS_RIGHT_X]:
			if stick_value(pad_id,x)!=Vector2.ZERO: wait_neutral[x] = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if s=="play" else Input.MOUSE_MODE_VISIBLE
	hud.queue_redraw()

func launch(training:bool, pattern_seed:int = randi()):
	duel = Duel.new(pattern_seed)
	duel.assist = profile.fields.assist
	duel.training = training
	hud.timer = 0
	hud.empty_echo_until = 0
	fx.clear_fx()
	hero.trail.history.clear()
	knight.trail.history.clear()
	cam.yaw = 0
	cam.pitch = 0.26
	cam.shake = 0
	finish_delay = 0
	change("play")
	refresh(0,true)

func handle(key:int):
	if key==KEY_F5:
		stats = not stats
	if mode in ["title","pause"]:
		var toggle:String = {KEY_F1:"reduced",KEY_F2:"calm",KEY_F3:"sound",KEY_F4:"low"}.get(key,"")
		if mode=="title" and key==KEY_G: toggle = "assist"
		if toggle!="":
			profile.fields[toggle] = not profile.fields[toggle]
			settings()
			save_error = not profile.store()
			return
	if mode=="title":
		if key in [KEY_ENTER,KEY_KP_ENTER,KEY_T]: launch(key==KEY_T)
		return
	if key==KEY_R and mode!="ending": launch(duel.training)
	elif key==KEY_M and mode in ["pause","result"]:
		duel = Duel.new()
		fx.clear_fx()
		change("title")
	elif key==KEY_ESCAPE and mode in ["play","pause"]: change("pause" if mode=="play" else "play")
	elif mode=="play":
		if key==KEY_TAB: duel.locked = not duel.locked
		elif KEYS.has(key): press = KEYS[key]

func select_pad(device:int):
	hud.pad_hints = device>=0
	if pad_id==device: return
	pad_id = device
	held_guard = false
	wait_neutral.clear()

func joy_changed(device:int,connected:bool):
	if mode=="title": hud.pad_hints = not Input.get_connected_joypads().is_empty()
	if connected or device!=pad_id: return
	select_pad(-1)
	if mode=="play": change("pause")

func _input(event):
	if not focused: return
	if event is InputEventKey and not event.echo:
		if mode=="play" and event.keycode in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_F]:
			held_keys[event.keycode] = event.pressed
		if event.pressed:
			hud.pad_hints = false
			handle(event.keycode)
	elif event is InputEventMouseMotion and mode=="play":
		cam.rotate_view(Vector2(0 if duel.locked else event.relative.x,event.relative.y)*0.003)
	elif event is InputEventMouseButton and event.pressed and mode=="play":
		if event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]: hud.pad_hints = false
		if event.button_index==MOUSE_BUTTON_LEFT: press = "light"
		if event.button_index==MOUSE_BUTTON_RIGHT: press = "heavy"
	elif event is InputEventJoypadMotion:
		var x:JoyAxis
		match event.axis:
			JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y: x = JOY_AXIS_LEFT_X
			JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y: x = JOY_AXIS_RIGHT_X
			_: return
		if stick_value(event.device,x)!=Vector2.ZERO: select_pad(event.device)
		# A stick can return to neutral and move again between physics ticks.
		elif event.device==pad_id: wait_neutral.erase(x)
	elif event is InputEventJoypadButton:
		var b:int = event.button_index
		if not event.pressed:
			if b==JOY_BUTTON_LEFT_SHOULDER and event.device==pad_id: held_guard = false
			return
		if mode=="play" and PAD.has(b):
			select_pad(event.device)
			if b==JOY_BUTTON_LEFT_SHOULDER: held_guard = true
			press = PAD[b]
			return
		var key:int
		if b==JOY_BUTTON_START and mode in ["title","play","pause"]: key = KEY_ENTER if mode=="title" else KEY_ESCAPE
		elif b==JOY_BUTTON_RIGHT_STICK and mode=="play": key = KEY_TAB
		elif b==JOY_BUTTON_BACK and mode in ["pause","result"]: key = KEY_M
		elif b==JOY_BUTTON_A and mode=="result": key = KEY_R
		elif b==JOY_BUTTON_Y and mode=="title": key = KEY_T
		else: return
		select_pad(event.device)
		handle(key)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		focused = false
		if mode=="play": change("pause")
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN: focused = true

func stick_value(device:int,x:JoyAxis) -> Vector2:
	var y := JOY_AXIS_LEFT_Y if x==JOY_AXIS_LEFT_X else JOY_AXIS_RIGHT_Y
	var v := Vector2(Input.get_joy_axis(device,x),Input.get_joy_axis(device,y))
	return v if v.length()>0.2 else Vector2.ZERO

func stick(x:JoyAxis) -> Vector2:
	if pad_id<0: return Vector2.ZERO
	var v := stick_value(pad_id,x)
	if v==Vector2.ZERO: wait_neutral.erase(x)
	return Vector2.ZERO if wait_neutral.has(x) else v

func drive():
	var x := float(held_keys.get(KEY_D,false))-float(held_keys.get(KEY_A,false))
	var z := float(held_keys.get(KEY_S,false))-float(held_keys.get(KEY_W,false))
	var axes := stick(JOY_AXIS_LEFT_X)+Vector2(x,z)
	var view := stick(JOY_AXIS_RIGHT_X)*0.054
	if duel.locked: view.x = 0
	cam.rotate_view(view)
	if duel.training and press=="echo" and duel.echoes.is_empty():
		hud.empty_echo_until = duel.ticks+90
	duel.step(cam.relative(axes.x,axes.y),press,held_keys.get(KEY_F,false) or held_guard)
	if not duel.echoes.is_empty() or duel.action=="echo": hud.empty_echo_until = 0
	press = ""
	var echo := ""
	var healing := ""
	var notice := ""
	for e in duel.events:
		fx.burst(e,duel)
		sound.play(e.id)
		if e.id in ["hit","hurt","parry","totality","finish"]: cam.shake = 0.059 if e.id=="hit" else 0.127
		if e.id=="echo": echo = "Dư Ảnh · "+e.text
		elif e.id=="heal": healing = e.text+" HP"
		elif e.text!="" and e.id not in ["warn","hit"]: notice = e.text
	if echo!="" or notice!="":
		hud.note = echo
		if notice!="": hud.note += ("  •  " if echo!="" else "")+notice
		if healing!="": hud.note += "  •  "+healing
		hud.timer = 0.81
	if duel.outcome!="":
		if duel.outcome=="won" and not duel.training:
			var k := "guide" if duel.assist else "normal"
			if profile.fields[k]==0 or duel.ticks<profile.fields[k]:
				profile.fields[k] = duel.ticks
				save_error = not profile.store()
		change("ending")
		finish_delay = 0.85

func refresh(dt:float,snap:=false):
	stage.animate(time,duel)
	hero.pose(duel,time)
	knight.pose(duel,time)
	cam.follow(duel,dt,mode=="title",snap)
	for obj in stage.relics:
		var pos:Vector3 = obj.global_position
		var chest := Geometry3D.get_closest_point_to_segment(pos,cam.position,duel.hero+Vector3.UP)
		var feet := Geometry3D.get_closest_point_to_segment(pos,cam.position,duel.hero)
		obj.visible = minf(pos.distance_to(chest),pos.distance_to(feet))>1.5
	fx.warn(duel)
	fx.update_fx(dt)
	hud.timer -= dt
	hud.queue_redraw()

func _physics_process(dt):
	if mode in ["pause","result"]: return
	if mode=="play": drive()
	if mode=="ending":
		finish_delay -= dt
		if finish_delay<=0: change("result")
	if duel.freeze==0 or mode=="ending": time += dt
	refresh(dt)
