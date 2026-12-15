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
		if stick(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)!=Vector2.ZERO: wait_neutral[JOY_AXIS_LEFT_X] = true
		if stick(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)!=Vector2.ZERO: wait_neutral[JOY_AXIS_RIGHT_X] = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if s=="play" else Input.MOUSE_MODE_VISIBLE
	hud.queue_redraw()

func launch(training:bool):
	duel = Duel.new()
	duel.assist = profile.fields.assist
	duel.training = training
	hud.timer = 0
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
	if pad_id==device: return
	pad_id = device
	held_guard = false
	wait_neutral.clear()

func joy_changed(device:int,connected:bool):
	if connected or device!=pad_id: return
	select_pad(-1)
	if mode=="play": change("pause")

func _input(event):
	if not focused: return
	if event is InputEventKey and not event.echo:
		if mode=="play" and event.keycode in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_F]:
			held_keys[event.keycode] = event.pressed
		if event.pressed: handle(event.keycode)
	elif event is InputEventMouseMotion and mode=="play":
		cam.rotate_view(Vector2(0 if duel.locked else event.relative.x,event.relative.y)*0.003)
	elif event is InputEventMouseButton and event.pressed and mode=="play":
		if event.button_index==MOUSE_BUTTON_LEFT: press = "light"
		if event.button_index==MOUSE_BUTTON_RIGHT: press = "heavy"
	elif event is InputEventJoypadMotion:
		if absf(event.axis_value)>0.2: select_pad(event.device)
		# A stick can return to neutral and move again between physics ticks.
		if event.device==pad_id and not wait_neutral.is_empty():
			stick(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
			stick(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
	elif event is InputEventJoypadButton:
		if event.pressed: select_pad(event.device)
		var b:int = event.button_index
		if b==JOY_BUTTON_LEFT_SHOULDER and event.device==pad_id and mode=="play": held_guard = event.pressed
		if not event.pressed: return
		if b==JOY_BUTTON_START: handle(KEY_ENTER if mode=="title" else KEY_ESCAPE)
		elif b==JOY_BUTTON_RIGHT_STICK: handle(KEY_TAB)
		elif b==JOY_BUTTON_BACK: handle(KEY_M)
		elif b==JOY_BUTTON_A and mode=="result": handle(KEY_R)
		elif b==JOY_BUTTON_Y and mode=="title": handle(KEY_T)
		elif mode=="play" and PAD.has(b): press = PAD[b]

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		focused = false
		if mode=="play": change("pause")
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN: focused = true

func stick(a:JoyAxis,b:JoyAxis) -> Vector2:
	if pad_id<0: return Vector2.ZERO
	var v := Vector2(Input.get_joy_axis(pad_id,a),Input.get_joy_axis(pad_id,b))
	if v.length()<=0.2: wait_neutral.erase(a)
	return v if v.length()>0.2 and not wait_neutral.has(a) else Vector2.ZERO

func drive():
	var x := float(held_keys.get(KEY_D,false))-float(held_keys.get(KEY_A,false))
	var z := float(held_keys.get(KEY_S,false))-float(held_keys.get(KEY_W,false))
	var axes := stick(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)+Vector2(x,z)
	var view := stick(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)*0.054
	if duel.locked: view.x = 0
	cam.rotate_view(view)
	duel.step(cam.relative(axes.x,axes.y),press,held_keys.get(KEY_F,false) or held_guard)
	press = ""
	for e in duel.events:
		fx.burst(e,duel)
		sound.play(e.id)
		if e.id in ["hit","hurt","parry","totality","finish"]: cam.shake = 0.059 if e.id=="hit" else 0.127
		if e.text!="" and e.id not in ["warn","hit"]:
			hud.note = e.text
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
	stage.animate(time,duel.phase)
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
