extends Node

const Duel = preload("res://game/core/duel.gd")
const Profile = preload("res://game/core/profile.gd")
const Vessel = preload("res://game/art/vessel.gd")
const Drake = preload("res://game/art/drake.gd")
const Empress = preload("res://game/art/empress.gd")
const COURT = preload("res://game/art/sanctum.gd")
const Omens = preload("res://game/art/omens.gd")
const Orbit = preload("res://game/art/orbit.gd")
const Chime = preload("res://game/sound/chime.gd")
const HUD = preload("res://game/ui/hud.gd")
const Commands = preload("res://game/input/commands.gd")
const ControlMenu = preload("res://game/ui/control_menu.gd")
const GearMenu = preload("res://game/ui/gear_menu.gd")
var controls := Commands.new()
var menu := ControlMenu.new()
var gear := GearMenu.new()
var duel := Duel.new()
var profile := Profile.new()
var hero := Vessel.new()
var knight := Vessel.new(true)
var dragon:Drake
var empress:Empress
var stage := COURT.new()
var fx := Omens.new()
var cam := Orbit.new()
var sound := Chime.new()
var hud := HUD.new()
var mode := "title"
var press:String:
	get: return controls.latest()
var time := 0.0
var stats := false
var save_error := false
var finish_delay := 0.0
var pad_id:int:
	get: return controls.pad_id
var focused := true
var held_guard:bool:
	get: return controls.held_guard
var held_keys:Dictionary:
	get: return controls.held_keys

func _ready():
	Input.joy_connection_changed.connect(joy_changed)
	profile.load_profile()
	controls.bindings.load_for(profile.path)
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

func change(s:String,restart:=false):
	sound.transition(s,restart)
	mode = s
	menu.visible = false
	controls.clear(s=="play")
	duel.queued = ""
	duel.expiry = 0
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if s=="play" else Input.MOUSE_MODE_VISIBLE
	hud.queue_redraw()

func select_encounter(spec:Duel.EncounterSpec):
	duel = Duel.new(randi(),spec)
	if duel.furnace and not dragon:
		dragon = Drake.new()
		add_child(dragon)
	if dragon: dragon.visible = duel.furnace!=null
	if duel.mirrors and not empress:
		empress = Empress.new()
		add_child(empress)
	if empress: empress.visible = duel.mirrors!=null
	knight.visible = duel.encounter==Duel.KNIGHT
	stage.select_arena(duel.furnace!=null,duel.mirrors)
	fx.clear_fx()
	refresh(0,true)

func launch(training:bool, pattern_seed:int = randi()):
	duel = Duel.new(pattern_seed,duel.encounter)
	duel.equip(gear.equipped)
	hero.equip_twins(duel.weapon==Duel.WeaponSpec.DUAL)
	controls.history.clear()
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
	change("play",true)
	refresh(0,true)

func handle(key:int):
	if key==KEY_F5:
		stats = not stats
		if not stats: controls.history.clear()
		hud.queue_redraw()
		return
	if mode in ["title","pause"]:
		if key==KEY_C:
			menu.open()
			hud.queue_redraw()
			return
		var toggle:String = {KEY_F1:"reduced",KEY_F2:"calm",KEY_F3:"sound",KEY_F4:"low"}.get(key,"")
		if mode=="title" and key==KEY_G: toggle = "assist"
		if toggle!="":
			profile.fields[toggle] = not profile.fields[toggle]
			settings()
			save_error = not profile.store()
			return
	if mode=="title":
		if key==KEY_B:
			gear.open()
			hud.queue_redraw()
			return
		if key in [KEY_1,KEY_2,KEY_3]:
			select_encounter({KEY_1:Duel.KNIGHT,KEY_2:Duel.DRAGON,KEY_3:Duel.EMPRESS}[key])
			return
		if key in [KEY_ENTER,KEY_KP_ENTER,KEY_T]: launch(key==KEY_T)
		return
	if key==KEY_R and mode!="ending": launch(duel.training)
	elif key==KEY_M and mode in ["pause","result"]:
		change("title")
		select_encounter(duel.encounter)
	elif key==KEY_ESCAPE and mode in ["play","pause"]: change("pause" if mode=="play" else "play")
	elif mode=="play":
		var action := controls.bindings.combat_action(Commands.Bindings.KEYBOARD,key,duel.skills.active)
		if action=="lock": duel.locked = not duel.locked
		else: controls.press(action)

func select_pad(device:int):
	hud.pad_hints = device>=0
	controls.select_pad(device)

func joy_changed(device:int,connected:bool):
	if mode=="title": hud.pad_hints = not Input.get_connected_joypads().is_empty()
	controls.connection(device,connected)
	if connected or device!=pad_id: return
	if menu.visible:
		menu.cancel()
		hud.queue_redraw()
	select_pad(-1)
	if mode=="play": change("pause")

func _input(event):
	if not focused or (event is InputEventKey and event.echo): return
	if menu.visible or gear.visible:
		if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton): return
		if not event.pressed: return
		if event is InputEventJoypadButton: select_pad(event.device)
		else: hud.pad_hints = false
		if gear.visible:
			gear.input(event)
			var choice:Array = gear.draft if gear.visible else gear.equipped
			hero.equip_twins(choice[0]==1)
		else: menu.input(controls.bindings,event)
		hud.queue_redraw()
		return
	if event is InputEventJoypadMotion:
		if controls.moved(event): select_pad(event.device)
		return
	if event is InputEventMouseMotion:
		if mode=="play": cam.rotate_view(Vector2(0 if duel.locked else event.relative.x,event.relative.y)*0.003)
		return
	if mode=="play":
		var action := controls.action_for(event,duel.skills.active)
		if action!="":
			controls.button(event,action)
			if event.pressed:
				hud.pad_hints = event is InputEventJoypadButton
				if action=="lock": duel.locked = not duel.locked
			return
	if event is InputEventKey and event.pressed:
		hud.pad_hints = false
		handle(event.keycode)
	elif event is InputEventJoypadButton and event.pressed:
		var b:int = event.button_index
		var key:int
		if b==JOY_BUTTON_START and mode in ["title","play","pause"]: key = KEY_ENTER if mode=="title" else KEY_ESCAPE
		elif b==JOY_BUTTON_X and mode in ["title","pause"]: key = KEY_C
		elif b==JOY_BUTTON_BACK and mode in ["pause","result"]: key = KEY_M
		elif b==JOY_BUTTON_A and mode=="result": key = KEY_R
		elif b==JOY_BUTTON_Y and mode=="title": key = KEY_T
		elif b==JOY_BUTTON_B and mode=="title": key = KEY_B
		elif mode=="title" and b in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:
			key = KEY_1 if b==JOY_BUTTON_DPAD_LEFT else KEY_2
		elif mode=="title" and b==JOY_BUTTON_DPAD_UP: key = KEY_3
		else: return
		select_pad(event.device)
		handle(key)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		focused = false
		if menu.visible:
			menu.cancel()
			hud.queue_redraw()
		if mode=="play": change("pause")
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN: focused = true

func drive():
	var frame := controls.input_frame(duel.ticks+1,cam,duel.locked,stats)
	if duel.training and frame.press=="echo" and duel.echoes.is_empty():
		hud.empty_echo_until = duel.ticks+90
	duel.step(frame.move_world,frame.press,frame.held)
	if not duel.echoes.is_empty() or duel.action=="echo": hud.empty_echo_until = 0
	var echo := ""
	var healing := ""
	var notice := ""
	for e in duel.events:
		fx.burst(e,duel)
		sound.play(e.id,duel.move)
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
		if duel.outcome=="won" and not duel.training and duel.encounter==Duel.KNIGHT and gear.classic():
			var k := "guide" if duel.assist else "normal"
			if profile.fields[k]==0 or duel.ticks<profile.fields[k]:
				profile.fields[k] = duel.ticks
				save_error = not profile.store()
		change("ending")
		finish_delay = 0.85

func refresh(dt:float,snap:=false):
	sound.advance(duel.phase,dt)
	stage.animate(time,duel)
	if duel.mirrors: empress.pose(duel,time)
	elif duel.furnace: dragon.pose(duel,time)
	else: knight.pose(duel,time)
	hero.pose(duel,time,knight if knight.visible else null)
	fx.sync_pose(duel,hero,knight)
	cam.follow(duel,dt,mode=="title",snap)
	if duel.mirrors: stage.hall.animate(duel,cam.position)
	for obj in stage.relics:
		if not knight.visible:
			obj.visible = false
			continue
		var pos:Vector3 = obj.global_position
		var chest := Geometry3D.get_closest_point_to_segment(pos,cam.position,duel.hero+Vector3.UP)
		var feet := Geometry3D.get_closest_point_to_segment(pos,cam.position,duel.hero)
		obj.visible = minf(pos.distance_to(chest),pos.distance_to(feet))>1.5
	fx.warn(duel)
	fx.update_fx(dt)
	hud.timer -= dt
	hud.queue_redraw()

func _physics_process(dt):
	if menu.visible or mode in ["pause","result"]: return
	if mode=="play": drive()
	if mode=="ending":
		finish_delay -= dt
		if finish_delay<=0: change("result")
	if duel.freeze==0 or mode=="ending": time += dt
	refresh(dt)
